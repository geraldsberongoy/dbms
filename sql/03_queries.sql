-- Deliverable 6: SQL query solutions
USE hospital_db;

-- Challenge 1: Patient Directory
SELECT PatientID,
       CONCAT(FirstName, ' ', LastName) AS PatientName,
       BirthDate,
       ContactNumber
FROM Patients
ORDER BY LastName, FirstName;

-- Challenge 2: Physician Directory
SELECT d.DoctorName, d.Specialization, dp.DepartmentName
FROM Doctors d
INNER JOIN Departments dp ON dp.DepartmentID = d.DepartmentID
ORDER BY dp.DepartmentName;

-- Challenge 3: Appointment Schedule
SELECT CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
       d.DoctorName,
       a.AppointmentDate,
       a.AppointmentStatus
FROM Appointments a
JOIN Patients p ON p.PatientID = a.PatientID
JOIN Doctors  d ON d.DoctorID  = a.DoctorID
ORDER BY a.AppointmentDate;

-- Challenge 4: Completed Consultations
SELECT CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
       d.DoctorName,
       c.Diagnosis,
       c.ConsultationDate
FROM Consultations c
JOIN Appointments a ON a.AppointmentID = c.AppointmentID
JOIN Patients     p ON p.PatientID     = a.PatientID
JOIN Doctors      d ON d.DoctorID      = a.DoctorID
WHERE a.AppointmentStatus = 'Completed'
ORDER BY c.ConsultationDate;

-- Challenge 5: Hospital Revenue (paid bills)
SELECT SUM(TotalAmount) AS TotalPaidRevenue
FROM Billing
WHERE PaymentStatus = 'Paid';

-- Challenge 6: Unpaid Patient Bills
SELECT CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
       b.BillingID,
       b.BillingDate,
       b.TotalAmount AS AmountDue
FROM Billing b
JOIN Patients p ON p.PatientID = b.PatientID
WHERE b.PaymentStatus IN ('Unpaid', 'Partially Paid');

-- Challenge 7: Physician Workload
SELECT d.DoctorName, COUNT(a.AppointmentID) AS CompletedAppointments
FROM Doctors d
LEFT JOIN Appointments a
       ON a.DoctorID = d.DoctorID AND a.AppointmentStatus = 'Completed'
GROUP BY d.DoctorID, d.DoctorName
ORDER BY CompletedAppointments DESC, d.DoctorName;

-- Challenge 8: Department Utilization
SELECT dp.DepartmentName, COUNT(a.AppointmentID) AS CompletedAppointments
FROM Departments dp
LEFT JOIN Doctors d       ON d.DepartmentID = dp.DepartmentID
LEFT JOIN Appointments a  ON a.DoctorID = d.DoctorID AND a.AppointmentStatus = 'Completed'
GROUP BY dp.DepartmentID, dp.DepartmentName
ORDER BY CompletedAppointments DESC, dp.DepartmentName;

-- Challenge 9: Patients Without Appointments
SELECT p.PatientID, CONCAT(p.FirstName, ' ', p.LastName) AS PatientName
FROM Patients p
LEFT JOIN Appointments a ON a.PatientID = p.PatientID
WHERE a.AppointmentID IS NULL;

-- Challenge 10: Highest Billing Amount
SELECT CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
       b.BillingID,
       b.TotalAmount
FROM Billing b
JOIN Patients p ON p.PatientID = b.PatientID
ORDER BY b.TotalAmount DESC
LIMIT 1;

-- Section XII / XIII: Management report metrics
SELECT
    (SELECT COUNT(*) FROM Patients)                                          AS RegisteredPatients,
    (SELECT COUNT(*) FROM Doctors)                                           AS Physicians,
    (SELECT COUNT(*) FROM Departments)                                       AS Departments,
    (SELECT COUNT(*) FROM Appointments)                                      AS TotalAppointments,
    (SELECT COUNT(*) FROM Appointments WHERE AppointmentStatus = 'Completed') AS CompletedAppointments,
    (SELECT COUNT(*) FROM Appointments WHERE AppointmentStatus = 'Scheduled') AS ScheduledAppointments,
    (SELECT COUNT(*) FROM Consultations)                                     AS Consultations,
    (SELECT COUNT(*) FROM Billing)                                           AS BillingRecords,
    (SELECT SUM(TotalAmount) FROM Billing)                                   AS TotalBilled,
    (SELECT SUM(TotalAmount) FROM Billing WHERE PaymentStatus = 'Paid')      AS TotalPaid,
    (SELECT SUM(TotalAmount) FROM Billing WHERE PaymentStatus <> 'Paid')     AS TotalUnpaid,
    (SELECT MAX(TotalAmount) FROM Billing)                                   AS HighestBill;
