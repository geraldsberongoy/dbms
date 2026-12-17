-- Deliverable 4: Database creation script (MySQL 8)
DROP DATABASE IF EXISTS hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE Departments (
    DepartmentID   INT AUTO_INCREMENT PRIMARY KEY,
    DepartmentName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Patients (
    PatientID     INT AUTO_INCREMENT PRIMARY KEY,
    FirstName     VARCHAR(50)  NOT NULL,
    LastName      VARCHAR(50)  NOT NULL,
    BirthDate     DATE         NOT NULL,
    Sex           VARCHAR(10),
    ContactNumber VARCHAR(20),
    Address       VARCHAR(200),
    CHECK (Sex IN ('Male', 'Female')),
    -- Blocks the same person being registered twice under different IDs.
    UNIQUE (FirstName, LastName, BirthDate)
);

CREATE TABLE Doctors (
    DoctorID       INT AUTO_INCREMENT PRIMARY KEY,
    DoctorName     VARCHAR(100) NOT NULL,
    Specialization VARCHAR(100),
    ContactNumber  VARCHAR(20),
    DepartmentID   INT NOT NULL,
    FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID)
);

CREATE TABLE Appointments (
    AppointmentID     INT AUTO_INCREMENT PRIMARY KEY,
    PatientID         INT         NOT NULL,
    DoctorID          INT         NOT NULL,
    AppointmentDate   DATETIME    NOT NULL,
    AppointmentStatus VARCHAR(20) NOT NULL,
    CHECK (AppointmentStatus IN ('Scheduled', 'Completed', 'Cancelled')),
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID),
    FOREIGN KEY (DoctorID)  REFERENCES Doctors(DoctorID),
    -- Same start time only; partial overlaps are not caught.
    UNIQUE (DoctorID, AppointmentDate)
);

CREATE TABLE Consultations (
    ConsultationID   INT AUTO_INCREMENT PRIMARY KEY,
    AppointmentID    INT NOT NULL UNIQUE,
    Diagnosis        VARCHAR(255),
    TreatmentNotes   TEXT,
    ConsultationDate DATE NOT NULL,
    FOREIGN KEY (AppointmentID) REFERENCES Appointments(AppointmentID)
);

CREATE TABLE Billing (
    BillingID      INT AUTO_INCREMENT PRIMARY KEY,
    PatientID      INT           NOT NULL,
    ConsultationID INT           NOT NULL UNIQUE,
    BillingDate    DATE          NOT NULL,
    TotalAmount    DECIMAL(10,2) NOT NULL,
    PaymentStatus  VARCHAR(20)   NOT NULL,
    CHECK (TotalAmount >= 0),
    CHECK (PaymentStatus IN ('Paid', 'Unpaid', 'Partially Paid')),
    FOREIGN KEY (PatientID)      REFERENCES Patients(PatientID),
    FOREIGN KEY (ConsultationID) REFERENCES Consultations(ConsultationID)
);

-- Enforces the design note: Billing.PatientID must match the consultation's appointment patient.
DELIMITER //
CREATE TRIGGER trg_billing_patient_match
BEFORE INSERT ON Billing
FOR EACH ROW
BEGIN
    IF NEW.PatientID <> (SELECT a.PatientID
                         FROM Consultations c
                         JOIN Appointments a ON a.AppointmentID = c.AppointmentID
                         WHERE c.ConsultationID = NEW.ConsultationID) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Billing.PatientID does not match the consultation patient';
    END IF;
END//
DELIMITER ;

-- Verification
SHOW TABLES;
DESCRIBE Departments;
DESCRIBE Patients;
DESCRIBE Doctors;
DESCRIBE Appointments;
DESCRIBE Consultations;
DESCRIBE Billing;
