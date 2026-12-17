-- Deliverable 5: Sample data insertion script (all records fictional)
USE hospital_db;

INSERT INTO Departments (DepartmentName) VALUES
('Cardiology'),
('Pediatrics'),
('Internal Medicine'),
('Orthopedics'),
('Neurology');

INSERT INTO Patients (FirstName, LastName, BirthDate, Sex, ContactNumber, Address) VALUES
('Juan',  'Cruz',    '1995-05-12', 'Male',   '09171234567', 'Manila'),
('Maria', 'Lopez',   '1988-08-20', 'Female', '09181234567', 'Quezon City'),
('Pedro', 'Garcia',  '2000-03-15', 'Male',   '09191234567', 'Pasig'),
('Ana',   'Reyes',   '1992-11-25', 'Female', '09201234567', 'Makati'),
('Carlo', 'Mendoza', '1985-07-10', 'Male',   '09211234567', 'Taguig');

INSERT INTO Doctors (DoctorName, Specialization, ContactNumber, DepartmentID) VALUES
('Dr. Santos', 'Cardiologist',       '09170000001', 1),
('Dr. Lim',    'Pediatrician',       '09170000002', 2),
('Dr. Reyes',  'Neurologist',        '09170000003', 5),
('Dr. Cruz',   'Internist',          '09170000004', 3),
('Dr. Tan',    'Orthopedic Surgeon', '09170000005', 4);

INSERT INTO Appointments (PatientID, DoctorID, AppointmentDate, AppointmentStatus) VALUES
(1, 1, '2026-11-10 09:00:00', 'Completed'),
(2, 3, '2026-11-10 10:00:00', 'Completed'),
(3, 2, '2026-11-11 11:00:00', 'Completed'),
(4, 4, '2026-11-12 14:00:00', 'Scheduled'),
(5, 5, '2026-11-13 15:00:00', 'Completed');

INSERT INTO Consultations (AppointmentID, Diagnosis, TreatmentNotes, ConsultationDate) VALUES
(1, 'Hypertension', 'Monitor blood pressure',       '2026-11-10'),
(2, 'Migraine',     'Prescribed medication',        '2026-11-10'),
(3, 'Fever',        'Rest and hydration',           '2026-11-11'),
(5, 'Back Pain',    'Physical therapy recommended', '2026-11-13');

INSERT INTO Billing (PatientID, ConsultationID, BillingDate, TotalAmount, PaymentStatus) VALUES
(1, 1, '2026-11-10', 1500, 'Paid'),
(2, 2, '2026-11-10', 2000, 'Paid'),
(3, 3, '2026-11-11', 1000, 'Unpaid'),
(5, 4, '2026-11-13', 2500, 'Paid');
