# Deliverable 2: Entity-Relationship Diagram (Crow's Foot)

Render to PNG: paste the block below into https://mermaid.live and export. GitHub and VS Code also render it.

Legend: `||` exactly one, `o|` zero or one, `o{` zero or many, `|{` one or many.

```mermaid
erDiagram
    DEPARTMENTS ||--o{ DOCTORS : "employs"
    PATIENTS ||--o{ APPOINTMENTS : "books"
    DOCTORS ||--o{ APPOINTMENTS : "attends"
    APPOINTMENTS ||--o| CONSULTATIONS : "results in"
    PATIENTS ||--o{ BILLING : "is billed"
    CONSULTATIONS ||--o| BILLING : "generates"

    DEPARTMENTS {
        INT DepartmentID PK
        VARCHAR(100) DepartmentName UK "NOT NULL"
    }
    PATIENTS {
        INT PatientID PK
        VARCHAR(50) FirstName "NOT NULL"
        VARCHAR(50) LastName "NOT NULL"
        DATE BirthDate "NOT NULL"
        VARCHAR(10) Sex
        VARCHAR(20) ContactNumber
        VARCHAR(200) Address
    }
    DOCTORS {
        INT DoctorID PK
        VARCHAR(100) DoctorName "NOT NULL"
        VARCHAR(100) Specialization
        VARCHAR(20) ContactNumber
        INT DepartmentID FK "NOT NULL"
    }
    APPOINTMENTS {
        INT AppointmentID PK
        INT PatientID FK "NOT NULL"
        INT DoctorID FK "NOT NULL, UK with AppointmentDate"
        DATETIME AppointmentDate "NOT NULL"
        VARCHAR(20) AppointmentStatus "Scheduled/Completed/Cancelled"
    }
    CONSULTATIONS {
        INT ConsultationID PK
        INT AppointmentID FK,UK "NOT NULL"
        VARCHAR(255) Diagnosis
        TEXT TreatmentNotes
        DATE ConsultationDate "NOT NULL"
    }
    BILLING {
        INT BillingID PK
        INT PatientID FK "NOT NULL"
        INT ConsultationID FK,UK "NOT NULL"
        DATE BillingDate "NOT NULL"
        DECIMAL(10_2) TotalAmount "NOT NULL, >= 0"
        VARCHAR(20) PaymentStatus "Paid/Unpaid/Partially Paid"
    }
```

## Mandatory and Optional Participation

| Relationship | Parent side | Child side |
|---|---|---|
| Departments to Doctors | Mandatory: a doctor must have a department (`NOT NULL` FK) | Optional: a department may have no doctors yet |
| Patients to Appointments | Mandatory for the appointment | Optional: a newly registered patient has none |
| Doctors to Appointments | Mandatory for the appointment | Optional: a new doctor has none |
| Appointments to Consultations | Mandatory for the consultation | Optional, max one (`UNIQUE` FK): scheduled or cancelled appointments have none |
| Patients to Billing | Mandatory for the bill | Optional |
| Consultations to Billing | Mandatory for the bill | Optional, max one (`UNIQUE` FK) |

## Design Challenge: Resolving Doctors and Patients Many-to-Many

A doctor sees many patients and a patient sees many doctors. A relational table cannot store a many-to-many link directly. `Appointments` is the associative (bridge) entity. Each row holds one `PatientID` and one `DoctorID`, so Patients 1:M Appointments M:1 Doctors. The bridge also carries the facts that belong to the meeting itself: date and time, and status.

## Extended ERD (Section XVII: Branches and EMR)

```mermaid
erDiagram
    DEPARTMENTS ||--o{ DOCTORS : "employs"
    PATIENTS ||--o{ APPOINTMENTS : "books"
    DOCTORS ||--o{ APPOINTMENTS : "attends"
    HOSPITALBRANCHES ||--o{ APPOINTMENTS : "hosts"
    APPOINTMENTS ||--o| CONSULTATIONS : "results in"
    PATIENTS ||--o{ BILLING : "is billed"
    CONSULTATIONS ||--o| BILLING : "generates"
    HOSPITALBRANCHES ||--o{ BILLING : "issues"
    DOCTORS ||--o{ DOCTORBRANCHASSIGNMENTS : "assigned"
    HOSPITALBRANCHES ||--o{ DOCTORBRANCHASSIGNMENTS : "staffs"
    PATIENTS ||--o| MEDICALRECORDS : "has"
    CONSULTATIONS ||--o{ PRESCRIPTIONS : "orders"
    CONSULTATIONS ||--o{ LABORATORYRESULTS : "requests"
    LABORATORYTESTS ||--o{ LABORATORYRESULTS : "defines"
    HOSPITALBRANCHES ||--o{ LABORATORYRESULTS : "performs"

    HOSPITALBRANCHES {
        INT BranchID PK
        VARCHAR(100) BranchName UK
        VARCHAR(50) City
        VARCHAR(200) Address
    }
    DOCTORBRANCHASSIGNMENTS {
        INT DoctorID PK,FK
        INT BranchID PK,FK
        DATE AssignedDate
    }
    MEDICALRECORDS {
        INT RecordID PK
        INT PatientID FK,UK
        VARCHAR(3) BloodType
        VARCHAR(255) Allergies
        VARCHAR(255) ChronicConditions
        DATE CreatedDate
    }
    PRESCRIPTIONS {
        INT PrescriptionID PK
        INT ConsultationID FK
        VARCHAR(100) MedicationName
        VARCHAR(50) Dosage
        VARCHAR(50) Frequency
        INT DurationDays
    }
    LABORATORYTESTS {
        INT TestID PK
        VARCHAR(100) TestName UK
        VARCHAR(255) Description
        DECIMAL(10_2) StandardFee
    }
    LABORATORYRESULTS {
        INT ResultID PK
        INT ConsultationID FK
        INT TestID FK
        INT BranchID FK
        VARCHAR(100) ResultValue
        VARCHAR(100) ReferenceRange
        DATE ResultDate
    }
```
