# Deliverable 1: Business Requirements Analysis
Medicare General Hospital (MGH) Hospital Management Database

## 1. Problem to Requirement Mapping

| Business problem | Database requirement | How it is enforced |
|---|---|---|
| Duplicate patient records | One unique ID per patient; block repeat registrations | `PatientID` PK, `UNIQUE (FirstName, LastName, BirthDate)` |
| Appointment conflicts | A doctor cannot have two appointments at the same start time | `UNIQUE (DoctorID, AppointmentDate)` |
| Incomplete medical histories | Every consultation is linked to an appointment, patient and doctor | FKs Consultations to Appointments to Patients/Doctors |
| Billing inconsistencies | Every bill is tied to exactly one consultation and the right patient | `Billing.ConsultationID UNIQUE` FK, trigger `trg_billing_patient_match` |
| Delayed reporting | Data can be aggregated directly with SQL | JOIN + aggregate queries (`03_queries.sql`) |
| Poor data integration | All data lives in one relational database | Six related tables in `hospital_db` |
| Data security concerns | Role-based access and views that hide diagnoses | Roles, GRANT/REVOKE, views (`05_security.sql`) |

## 2. Entities and Attributes

| Entity | Primary key | Attributes | Foreign keys |
|---|---|---|---|
| Patients | PatientID | FirstName, LastName, BirthDate, Sex, ContactNumber, Address | none |
| Departments | DepartmentID | DepartmentName | none |
| Doctors | DoctorID | DoctorName, Specialization, ContactNumber | DepartmentID |
| Appointments | AppointmentID | AppointmentDate, AppointmentStatus (Scheduled/Completed/Cancelled) | PatientID, DoctorID |
| Consultations | ConsultationID | Diagnosis, TreatmentNotes, ConsultationDate | AppointmentID (unique) |
| Billing | BillingID | BillingDate, TotalAmount, PaymentStatus (Paid/Unpaid/Partially Paid) | PatientID, ConsultationID (unique) |

## 3. Relationships

| Parent | Child | Cardinality | Business rule |
|---|---|---|---|
| Departments | Doctors | 1 : M | A department has many doctors. Each doctor belongs to exactly one department. |
| Patients | Appointments | 1 : M | A patient may book many appointments. Each appointment is for one patient. |
| Doctors | Appointments | 1 : M | A doctor handles many appointments. Each appointment has one doctor. |
| Appointments | Consultations | 1 : 0..1 | An appointment produces at most one consultation (none if cancelled/not yet held). |
| Patients | Billing | 1 : M | A patient may receive many bills. |
| Consultations | Billing | 1 : 0..1 | A consultation generates at most one bill. |

## 4. Guide Questions

**Why should patient records be separated from appointment records?**
A patient exists once but books many appointments. Storing patient details on every appointment repeats the name, address and contact number. Repeated data drifts out of sync when one copy is updated. Separate tables store each patient once and link appointments by `PatientID`.

**Can one patient have multiple appointments?**
Yes. Patients to Appointments is one-to-many. Juan Cruz, for example, could see Cardiology and Neurology on different days.

**Can one physician attend to multiple patients?**
Yes. Doctors to Appointments is one-to-many. Each appointment row pairs one doctor with one patient at one time.

**Why should the database maintain separate department information?**
Department names are stored once and referenced by ID. A renamed department needs one update. Department reports (utilization, revenue) group by a clean key, and typos such as "Cardiolgy" cannot create a phantom department.

**What problems may occur if consultations and billing are stored in one table?**
- Insert anomaly: a consultation cannot be saved before the bill amount is known.
- Update anomaly: correcting a diagnosis touches financial rows, and the reverse.
- Delete anomaly: deleting a voided bill also deletes the medical record.
- Security: billing staff would see diagnoses they have no need to see.
- Nulls: consultations without bills leave empty billing columns.
