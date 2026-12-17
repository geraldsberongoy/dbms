-- Section XVII: Hospital expansion and electronic medical records
-- Run after 01-05. Extends hospital_db. Existing rows are assigned to the Manila main branch.
USE hospital_db;

CREATE TABLE HospitalBranches (
    BranchID   INT AUTO_INCREMENT PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL UNIQUE,
    City       VARCHAR(50)  NOT NULL,
    Address    VARCHAR(200)
);

-- Resolves doctors <-> branches many-to-many.
CREATE TABLE DoctorBranchAssignments (
    DoctorID     INT  NOT NULL,
    BranchID     INT  NOT NULL,
    AssignedDate DATE NOT NULL,
    PRIMARY KEY (DoctorID, BranchID),
    FOREIGN KEY (DoctorID) REFERENCES Doctors(DoctorID),
    FOREIGN KEY (BranchID) REFERENCES HospitalBranches(BranchID)
);

-- One central EMR per patient, shared by all branches.
CREATE TABLE MedicalRecords (
    RecordID          INT AUTO_INCREMENT PRIMARY KEY,
    PatientID         INT NOT NULL UNIQUE,
    BloodType         VARCHAR(3),
    Allergies         VARCHAR(255),
    ChronicConditions VARCHAR(255),
    CreatedDate       DATE NOT NULL,
    CHECK (BloodType IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    FOREIGN KEY (PatientID) REFERENCES Patients(PatientID)
);

CREATE TABLE Prescriptions (
    PrescriptionID INT AUTO_INCREMENT PRIMARY KEY,
    ConsultationID INT          NOT NULL,
    MedicationName VARCHAR(100) NOT NULL,
    Dosage         VARCHAR(50)  NOT NULL,
    Frequency      VARCHAR(50)  NOT NULL,
    DurationDays   INT          NOT NULL,
    CHECK (DurationDays > 0),
    FOREIGN KEY (ConsultationID) REFERENCES Consultations(ConsultationID)
);

-- Catalog of available tests.
CREATE TABLE LaboratoryTests (
    TestID      INT AUTO_INCREMENT PRIMARY KEY,
    TestName    VARCHAR(100)  NOT NULL UNIQUE,
    Description VARCHAR(255),
    StandardFee DECIMAL(10,2) NOT NULL,
    CHECK (StandardFee >= 0)
);

CREATE TABLE LaboratoryResults (
    ResultID       INT AUTO_INCREMENT PRIMARY KEY,
    ConsultationID INT          NOT NULL,
    TestID         INT          NOT NULL,
    BranchID       INT          NOT NULL,
    ResultValue    VARCHAR(100) NOT NULL,
    ReferenceRange VARCHAR(100),
    ResultDate     DATE         NOT NULL,
    FOREIGN KEY (ConsultationID) REFERENCES Consultations(ConsultationID),
    FOREIGN KEY (TestID)         REFERENCES LaboratoryTests(TestID),
    FOREIGN KEY (BranchID)       REFERENCES HospitalBranches(BranchID)
);

INSERT INTO HospitalBranches (BranchName, City, Address) VALUES
('MGH Main',        'Manila',      'Taft Avenue, Manila'),
('MGH Quezon City', 'Quezon City', 'Commonwealth Avenue, Quezon City'),
('MGH Makati',      'Makati',      'Ayala Avenue, Makati'),
('MGH Pasig',       'Pasig',       'Ortigas Avenue, Pasig');

-- Appointments and bills now belong to a branch.
ALTER TABLE Appointments ADD COLUMN BranchID INT NOT NULL DEFAULT 1,
    ADD FOREIGN KEY (BranchID) REFERENCES HospitalBranches(BranchID);
ALTER TABLE Billing ADD COLUMN BranchID INT NOT NULL DEFAULT 1,
    ADD FOREIGN KEY (BranchID) REFERENCES HospitalBranches(BranchID);

UPDATE Appointments SET BranchID = 2 WHERE AppointmentID = 2;
UPDATE Appointments SET BranchID = 3 WHERE AppointmentID = 5;
UPDATE Billing b JOIN Consultations c ON c.ConsultationID = b.ConsultationID
                 JOIN Appointments  a ON a.AppointmentID  = c.AppointmentID
SET b.BranchID = a.BranchID;

INSERT INTO DoctorBranchAssignments (DoctorID, BranchID, AssignedDate) VALUES
(1, 1, '2026-01-05'), (1, 3, '2026-06-01'),
(2, 1, '2026-01-05'),
(3, 1, '2026-01-05'), (3, 2, '2026-03-15'), (3, 4, '2026-07-01'),
(4, 1, '2026-01-05'),
(5, 3, '2026-02-10');

INSERT INTO MedicalRecords (PatientID, BloodType, Allergies, ChronicConditions, CreatedDate) VALUES
(1, 'O+',  'None',       'Hypertension', '2026-11-10'),
(2, 'A+',  'Penicillin', NULL,           '2026-11-10'),
(3, 'B+',  'None',       NULL,           '2026-11-11'),
(4, 'AB-', 'Shellfish',  'Asthma',       '2026-11-12'),
(5, 'O-',  'None',       NULL,           '2026-11-13');

INSERT INTO Prescriptions (ConsultationID, MedicationName, Dosage, Frequency, DurationDays) VALUES
(1, 'Amlodipine',  '5 mg',   'Once daily',        30),
(2, 'Sumatriptan', '50 mg',  'As needed',         10),
(3, 'Paracetamol', '500 mg', 'Every 6 hours',     3),
(4, 'Ibuprofen',   '400 mg', 'Twice daily',       7);

INSERT INTO LaboratoryTests (TestName, Description, StandardFee) VALUES
('Complete Blood Count', 'CBC with differential', 350),
('Lipid Profile',        'Cholesterol panel',     800),
('Electrocardiogram',    '12-lead ECG',           600),
('Lumbar X-Ray',         'Lumbar spine AP/L',     900);

INSERT INTO LaboratoryResults (ConsultationID, TestID, BranchID, ResultValue, ReferenceRange, ResultDate) VALUES
(1, 2, 1, 'LDL 160 mg/dL',  '< 100 mg/dL',  '2026-11-10'),
(1, 3, 1, 'Sinus rhythm',   'Normal',       '2026-11-10'),
(3, 1, 1, 'WBC 12.1 x10^9/L','4.0-11.0',    '2026-11-11'),
(4, 4, 3, 'Mild degenerative changes', 'Normal', '2026-11-13');

-- Q1: All consultations across branches
SELECT hb.BranchName,
       CONCAT(p.FirstName, ' ', p.LastName) AS PatientName,
       d.DoctorName,
       c.Diagnosis,
       c.ConsultationDate
FROM Consultations c
JOIN Appointments     a  ON a.AppointmentID = c.AppointmentID
JOIN HospitalBranches hb ON hb.BranchID     = a.BranchID
JOIN Patients         p  ON p.PatientID     = a.PatientID
JOIN Doctors          d  ON d.DoctorID      = a.DoctorID
ORDER BY hb.BranchName, c.ConsultationDate;

-- Q2: Physicians assigned to multiple branches
SELECT d.DoctorName,
       COUNT(*) AS BranchCount,
       GROUP_CONCAT(hb.BranchName ORDER BY hb.BranchName SEPARATOR ', ') AS Branches
FROM DoctorBranchAssignments dba
JOIN Doctors          d  ON d.DoctorID  = dba.DoctorID
JOIN HospitalBranches hb ON hb.BranchID = dba.BranchID
GROUP BY d.DoctorID, d.DoctorName
HAVING COUNT(*) > 1;

-- Q3: Revenue per branch
SELECT hb.BranchName,
       COALESCE(SUM(b.TotalAmount), 0) AS TotalBilled,
       COALESCE(SUM(CASE WHEN b.PaymentStatus = 'Paid' THEN b.TotalAmount END), 0) AS PaidRevenue
FROM HospitalBranches hb
LEFT JOIN Billing b ON b.BranchID = hb.BranchID
GROUP BY hb.BranchID, hb.BranchName
ORDER BY PaidRevenue DESC;

-- Q4: One patient's consultation history (Juan Cruz, PatientID 1)
SELECT c.ConsultationDate, hb.BranchName, d.DoctorName, c.Diagnosis, c.TreatmentNotes,
       GROUP_CONCAT(DISTINCT pr.MedicationName SEPARATOR ', ') AS Medications
FROM Consultations c
JOIN Appointments     a  ON a.AppointmentID = c.AppointmentID
JOIN HospitalBranches hb ON hb.BranchID     = a.BranchID
JOIN Doctors          d  ON d.DoctorID      = a.DoctorID
LEFT JOIN Prescriptions pr ON pr.ConsultationID = c.ConsultationID
WHERE a.PatientID = 1
GROUP BY c.ConsultationID, c.ConsultationDate, hb.BranchName, d.DoctorName, c.Diagnosis, c.TreatmentNotes
ORDER BY c.ConsultationDate DESC;

-- Q5: Departments with the highest consultation volume
SELECT dp.DepartmentName, COUNT(c.ConsultationID) AS Consultations
FROM Departments dp
LEFT JOIN Doctors       d ON d.DepartmentID  = dp.DepartmentID
LEFT JOIN Appointments  a ON a.DoctorID      = d.DoctorID
LEFT JOIN Consultations c ON c.AppointmentID = a.AppointmentID
GROUP BY dp.DepartmentID, dp.DepartmentName
ORDER BY Consultations DESC, dp.DepartmentName;
