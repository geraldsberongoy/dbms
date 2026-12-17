-- Deliverable 8: Transaction demonstration
-- Each part is self-contained so it can run as a single batch in phpMyAdmin's SQL tab.
USE hospital_db;

-- Part A: successful transaction (bill of 1,800) on a new completed appointment with no consultation.
INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, AppointmentStatus)
VALUES (4, 4, '2026-11-14 09:00:00', 'Completed');
SET @appt = LAST_INSERT_ID();

START TRANSACTION;
INSERT INTO Consultations (AppointmentID, Diagnosis, TreatmentNotes, ConsultationDate)
VALUES (@appt, 'Gastritis', 'Antacids and diet modification', '2026-11-14');
SET @cons = LAST_INSERT_ID();
INSERT INTO Billing (PatientID, ConsultationID, BillingDate, TotalAmount, PaymentStatus)
VALUES (4, @cons, '2026-11-14', 1800, 'Unpaid');
COMMIT;

SELECT c.ConsultationID, c.Diagnosis, b.BillingID, b.TotalAmount, b.PaymentStatus
FROM Consultations c JOIN Billing b ON b.ConsultationID = c.ConsultationID
WHERE c.AppointmentID = @appt;

-- Part B1: procedure that records a consultation and its bill as one transaction, rolling back on any error.
DELIMITER //
CREATE PROCEDURE record_consultation_with_bill(
    IN p_appt INT, IN p_patient INT, IN p_diag VARCHAR(255),
    IN p_notes TEXT, IN p_date DATE, IN p_amount DECIMAL(10,2))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Transaction failed: rolled back' AS Result;
    END;

    START TRANSACTION;
    INSERT INTO Consultations (AppointmentID, Diagnosis, TreatmentNotes, ConsultationDate)
    VALUES (p_appt, p_diag, p_notes, p_date);
    INSERT INTO Billing (PatientID, ConsultationID, BillingDate, TotalAmount, PaymentStatus)
    VALUES (p_patient, LAST_INSERT_ID(), p_date, p_amount, 'Unpaid');
    COMMIT;
    SELECT 'Transaction committed' AS Result;
END//
DELIMITER ;

-- Part B2: failed transaction. The bill is negative, which violates CHECK (TotalAmount >= 0).
INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, AppointmentStatus)
VALUES (1, 1, '2026-11-15 09:00:00', 'Completed');
SET @appt2 = LAST_INSERT_ID();

CALL record_consultation_with_bill(@appt2, 1, 'Chest Pain', 'ECG ordered', '2026-11-15', -1800);

-- Proof: no orphan consultation was left behind (expect 0).
SELECT COUNT(*) AS ConsultationsForFailedAppointment
FROM Consultations c
JOIN Appointments a ON a.AppointmentID = c.AppointmentID
WHERE a.AppointmentDate = '2026-11-15 09:00:00' AND a.DoctorID = 1;

-- Part B3: the same call with a valid amount commits both rows.
CALL record_consultation_with_bill(
    (SELECT AppointmentID FROM Appointments WHERE AppointmentDate = '2026-11-15 09:00:00' AND DoctorID = 1),
    1, 'Chest Pain', 'ECG ordered', '2026-11-15', 1800);

SELECT c.ConsultationID, c.Diagnosis, b.BillingID, b.TotalAmount
FROM Consultations c
JOIN Appointments a ON a.AppointmentID = c.AppointmentID
JOIN Billing b      ON b.ConsultationID = c.ConsultationID
WHERE a.AppointmentDate = '2026-11-15 09:00:00' AND a.DoctorID = 1;

-- Cleanup: remove the demo rows so section XIII expected results still hold.
DELETE b FROM Billing b
JOIN Consultations c ON c.ConsultationID = b.ConsultationID
JOIN Appointments a  ON a.AppointmentID  = c.AppointmentID
WHERE a.AppointmentDate IN ('2026-11-14 09:00:00', '2026-11-15 09:00:00');
DELETE c FROM Consultations c
JOIN Appointments a ON a.AppointmentID = c.AppointmentID
WHERE a.AppointmentDate IN ('2026-11-14 09:00:00', '2026-11-15 09:00:00');
DELETE FROM Appointments WHERE AppointmentDate IN ('2026-11-14 09:00:00', '2026-11-15 09:00:00');
DROP PROCEDURE record_consultation_with_bill;
