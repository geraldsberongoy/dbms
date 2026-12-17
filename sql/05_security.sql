-- Deliverable 9 (SQL part): Role-based access control
USE hospital_db;

-- Advanced requirement: schedule view with no diagnoses.
CREATE OR REPLACE VIEW vw_appointment_schedule AS
SELECT a.AppointmentID,
       CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
       d.DoctorName,
       dp.DepartmentName,
       a.AppointmentDate,
       a.AppointmentStatus
FROM Appointments a
JOIN Patients    p  ON p.PatientID     = a.PatientID
JOIN Doctors     d  ON d.DoctorID      = a.DoctorID
JOIN Departments dp ON dp.DepartmentID = d.DepartmentID;

-- Physicians see only their own patients' consultations.
-- Login name convention: doctor_<DoctorID>, e.g. doctor_1.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_my_consultations AS
SELECT c.ConsultationID,
       CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
       a.AppointmentDate,
       c.Diagnosis,
       c.TreatmentNotes,
       c.ConsultationDate
FROM Consultations c
JOIN Appointments a ON a.AppointmentID = c.AppointmentID
JOIN Patients     p ON p.PatientID     = a.PatientID
WHERE CONCAT('doctor_', a.DoctorID) = SUBSTRING_INDEX(USER(), '@', 1);

-- Billing view with no diagnosis.
CREATE OR REPLACE VIEW vw_billing AS
SELECT b.BillingID,
       CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
       b.BillingDate,
       b.TotalAmount,
       b.PaymentStatus
FROM Billing b
JOIN Patients p ON p.PatientID = b.PatientID;

-- Aggregates only, no patient-level rows.
CREATE OR REPLACE VIEW vw_department_summary AS
SELECT dp.DepartmentName,
       COUNT(a.AppointmentID) AS CompletedAppointments,
       COALESCE(SUM(b.TotalAmount), 0) AS TotalBilled,
       COALESCE(SUM(CASE WHEN b.PaymentStatus = 'Paid' THEN b.TotalAmount END), 0) AS TotalPaid
FROM Departments dp
LEFT JOIN Doctors d       ON d.DepartmentID = dp.DepartmentID
LEFT JOIN Appointments a  ON a.DoctorID = d.DoctorID AND a.AppointmentStatus = 'Completed'
LEFT JOIN Consultations c ON c.AppointmentID = a.AppointmentID
LEFT JOIN Billing b       ON b.ConsultationID = c.ConsultationID
GROUP BY dp.DepartmentID, dp.DepartmentName;

DROP ROLE IF EXISTS r_dba, r_physician, r_receptionist, r_billing, r_manager;
CREATE ROLE r_dba, r_physician, r_receptionist, r_billing, r_manager;

GRANT ALL PRIVILEGES ON hospital_db.* TO r_dba WITH GRANT OPTION;

GRANT SELECT ON hospital_db.vw_my_consultations TO r_physician;
GRANT SELECT ON hospital_db.vw_appointment_schedule TO r_physician;
GRANT SELECT, INSERT, UPDATE ON hospital_db.Consultations TO r_physician;

GRANT SELECT, INSERT, UPDATE ON hospital_db.Patients TO r_receptionist;
GRANT SELECT, INSERT, UPDATE ON hospital_db.Appointments TO r_receptionist;
GRANT SELECT ON hospital_db.Doctors TO r_receptionist;
GRANT SELECT ON hospital_db.Departments TO r_receptionist;
GRANT SELECT ON hospital_db.vw_appointment_schedule TO r_receptionist;

GRANT SELECT, INSERT, UPDATE ON hospital_db.Billing TO r_billing;
GRANT SELECT ON hospital_db.vw_billing TO r_billing;

GRANT SELECT ON hospital_db.vw_department_summary TO r_manager;

-- Sample accounts (fictional; change passwords before any real use).
DROP USER IF EXISTS 'mgh_dba'@'%', 'doctor_1'@'%', 'mgh_reception'@'%', 'mgh_billing'@'%', 'mgh_manager'@'%';
CREATE USER 'mgh_dba'@'%'       IDENTIFIED BY 'ChangeMe#Dba1';
CREATE USER 'doctor_1'@'%'      IDENTIFIED BY 'ChangeMe#Doc1';
CREATE USER 'mgh_reception'@'%' IDENTIFIED BY 'ChangeMe#Rec1';
CREATE USER 'mgh_billing'@'%'   IDENTIFIED BY 'ChangeMe#Bil1';
CREATE USER 'mgh_manager'@'%'   IDENTIFIED BY 'ChangeMe#Mgr1';

GRANT r_dba          TO 'mgh_dba'@'%';
GRANT r_physician    TO 'doctor_1'@'%';
GRANT r_receptionist TO 'mgh_reception'@'%';
GRANT r_billing      TO 'mgh_billing'@'%';
GRANT r_manager      TO 'mgh_manager'@'%';

SET DEFAULT ROLE ALL TO 'mgh_dba'@'%', 'doctor_1'@'%', 'mgh_reception'@'%', 'mgh_billing'@'%', 'mgh_manager'@'%';

-- REVOKE example: receptionists may not edit doctor records.
GRANT UPDATE ON hospital_db.Doctors TO r_receptionist;
REVOKE UPDATE ON hospital_db.Doctors FROM r_receptionist;

SHOW GRANTS FOR 'mgh_reception'@'%' USING r_receptionist;
SELECT * FROM vw_appointment_schedule;
