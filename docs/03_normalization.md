# Deliverable 3: Normalized Database Schema

## Starting Point: Unnormalized Spreadsheet (UNF)

| PatientID | PatientName | DoctorName | Department | Diagnosis | ConsultationDate |
|---|---|---|---|---|---|
| P001 | Juan Cruz | Dr. Santos | Cardiology | Hypertension | Nov 10 |
| P001 | Juan Cruz | Dr. Reyes | Neurology | Migraine | Nov 12 |
| P002 | Maria Lopez | Dr. Santos | Cardiology | Arrhythmia | Nov 13 |
| P003 | Pedro Garcia | Dr. Lim | Pediatrics | Fever | Nov 14 |

Problems:
- `PatientName` holds two facts (first and last name).
- `PatientID` alone does not identify a row, because P001 appears twice.
- "Juan Cruz" and "Dr. Santos / Cardiology" repeat.
- The date has no year.

## Functional Dependencies

| # | Dependency | Meaning |
|---|---|---|
| FD1 | PatientID → FirstName, LastName | A patient ID fixes the patient's name |
| FD2 | DoctorName → Department | A doctor works in one department |
| FD3 | PatientID, DoctorName, ConsultationDate → Diagnosis | One visit produces one diagnosis |

`DoctorName` stands in for a doctor key here. In the final schema it becomes `DoctorID`.

## Part A: First Normal Form (1NF)

Rules: atomic values, no repeating groups, and a key that identifies each row.

Changes:
- Split `PatientName` into `FirstName` and `LastName`.
- Store `ConsultationDate` as a full `DATE` (2026-11-10).
- Choose the composite key **(PatientID, DoctorName, ConsultationDate)**.

**ConsultationRecord_1NF** (<u>PatientID</u>, FirstName, LastName, <u>DoctorName</u>, Department, Diagnosis, <u>ConsultationDate</u>)

| PatientID | FirstName | LastName | DoctorName | Department | Diagnosis | ConsultationDate |
|---|---|---|---|---|---|---|
| P001 | Juan | Cruz | Dr. Santos | Cardiology | Hypertension | 2026-11-10 |
| P001 | Juan | Cruz | Dr. Reyes | Neurology | Migraine | 2026-11-12 |
| P002 | Maria | Lopez | Dr. Santos | Cardiology | Arrhythmia | 2026-11-13 |
| P003 | Pedro | Garcia | Dr. Lim | Pediatrics | Fever | 2026-11-14 |

## Part B: Second Normal Form (2NF)

Rule: no non-key attribute may depend on only part of the composite key.

Partial dependencies found:
- FD1: FirstName, LastName depend on `PatientID` only.
- FD2: Department depends on `DoctorName` only.

Move each partial dependency into its own table:

**Patients** (<u>PatientID</u>, FirstName, LastName)

**Doctors** (<u>DoctorName</u>, Department)

**Consultations** (<u>PatientID</u>, <u>DoctorName</u>, <u>ConsultationDate</u>, Diagnosis)

Diagnosis depends on the whole key (FD3), so it stays in Consultations.

## Part C: Third Normal Form (3NF)

Rule: no non-key attribute may depend on another non-key attribute (no transitive dependency).

The Doctors table stores the department as free text. A department also has facts of its own, such as its name and in future its head or floor. Those facts would follow the chain DoctorID → DepartmentID → DepartmentName. Move departments to their own table.

Also introduce surrogate keys:
- `DoctorID` replaces `DoctorName`, since two doctors can share a name.
- `AppointmentID` and `ConsultationID` replace the three-column composite key.

The visit splits into the **Appointment** (who, with whom, when) and the **Consultation** (the clinical result). This also keeps scheduled and cancelled visits that have no diagnosis.

### Final 3NF Schema

| Table | Key | Attributes | Dependencies |
|---|---|---|---|
| **Departments** | <u>DepartmentID</u> | DepartmentName (UNIQUE) | DepartmentID → DepartmentName |
| **Patients** | <u>PatientID</u> | FirstName, LastName, BirthDate, Sex, ContactNumber, Address | PatientID → all |
| **Doctors** | <u>DoctorID</u> | DoctorName, Specialization, ContactNumber, *DepartmentID* | DoctorID → all |
| **Appointments** | <u>AppointmentID</u> | *PatientID*, *DoctorID*, AppointmentDate, AppointmentStatus | AppointmentID → all; (DoctorID, AppointmentDate) is a candidate key |
| **Consultations** | <u>ConsultationID</u> | *AppointmentID* (UNIQUE), Diagnosis, TreatmentNotes, ConsultationDate | ConsultationID → all; AppointmentID is a candidate key |
| **Billing** | <u>BillingID</u> | *PatientID*, *ConsultationID* (UNIQUE), BillingDate, TotalAmount, PaymentStatus | BillingID → all; ConsultationID is a candidate key |

Underline = primary key. Italic = foreign key.

Every determinant in each table is a candidate key, so the schema is also in BCNF.

Note on `Billing.PatientID`: it can be derived through Consultation → Appointment → Patient. The lab specification keeps it for direct billing lookups. Trigger `trg_billing_patient_match` keeps it consistent with the consultation's patient.

### Spreadsheet Data in the 3NF Tables

Departments: (1, Cardiology), (2, Pediatrics), (5, Neurology)

Doctors: (1, Dr. Santos, 1), (2, Dr. Lim, 2), (3, Dr. Reyes, 5)

| AppointmentID | PatientID | DoctorID | AppointmentDate |
|---|---|---|---|
| 1 | P001 | 1 | 2026-11-10 |
| 2 | P001 | 3 | 2026-11-12 |
| 3 | P002 | 1 | 2026-11-13 |
| 4 | P003 | 2 | 2026-11-14 |

| ConsultationID | AppointmentID | Diagnosis |
|---|---|---|
| 1 | 1 | Hypertension |
| 2 | 2 | Migraine |
| 3 | 3 | Arrhythmia |
| 4 | 4 | Fever |

## Guide Questions

**What information is duplicated?**
Juan Cruz's name appears twice. Dr. Santos and Cardiology appear twice. In a real spreadsheet every visit repeats the full patient and doctor details.

**What problems may arise when a doctor's department changes?**
Update anomaly: every row for that doctor must change. If one row is missed, the doctor appears in two departments, and department reports become wrong. Insert anomaly: a new doctor cannot be recorded until they have a patient. Delete anomaly: deleting Pedro Garcia's only visit also deletes the fact that Dr. Lim is in Pediatrics.

**How does normalization improve database consistency?**
Each fact is stored once. An update happens in one place, so copies cannot disagree. Foreign keys then guarantee that every reference points to a real row.

**Why should physician information be stored separately from patient information?**
Doctors and patients are independent entities with different lifecycles and attributes. Separate tables avoid repetition, let each be added without the other, and allow different access rules for staff data and patient data.
