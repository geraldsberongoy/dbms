# Section XVII: Hospital Expansion and Electronic Medical Records

Script: `sql/06_advanced_branches.sql`. The extended ERD is in `02_erd.md`.

## New Entities

| Entity | Key | Purpose |
|---|---|---|
| HospitalBranches | BranchID | Manila (Main), Quezon City, Makati, Pasig |
| DoctorBranchAssignments | (DoctorID, BranchID) | Bridge table: a doctor works at many branches |
| MedicalRecords | RecordID, PatientID UNIQUE | One central EMR per patient, shared across branches |
| Prescriptions | PrescriptionID | Medications ordered in a consultation |
| LaboratoryTests | TestID | Catalog of available tests and fees |
| LaboratoryResults | ResultID | A test performed for a consultation at a branch |

`Appointments` and `Billing` gain a `BranchID` foreign key, so each branch keeps its own bills.

## Query Results

| Query | Result |
|---|---|
| Consultations across branches | 4 rows: Main 2, Makati 1, Quezon City 1 |
| Doctors at multiple branches | Dr. Reyes (3), Dr. Santos (2) |
| Revenue per branch (paid) | Makati 2,500; Quezon City 2,000; Main 1,500 (+1,000 unpaid); Pasig 0 |
| Juan Cruz history | 2026-11-10, Main, Dr. Santos, Hypertension, Amlodipine |
| Consultation volume by department | Cardiology, Neurology, Orthopedics, Pediatrics 1 each; Internal Medicine 0 |

## Design Questions

**How should the database prevent duplicate patient registration across branches?**
Keep a single central `Patients` table, not one per branch. All branches look up the patient before registering them. Enforce a unique natural key: the current `UNIQUE (FirstName, LastName, BirthDate)`, or better a national ID such as PhilSys or PhilHealth number. Add a search-first registration screen with fuzzy matching on name and birthdate.

**How can role-based access control be implemented?**
Use MySQL roles (`CREATE ROLE`) for each job function, grant privileges to the roles, and assign roles to users, as in `05_security.sql`. Make access branch-aware: map each user to a branch and filter views on it (`WHERE BranchID = user's branch`). For physicians, allow the full EMR only for patients they have an appointment with.

**How can the hospital maintain data consistency across multiple locations?**
- Run one central primary database that all branches write to.
- Use foreign keys and transactions, as in the single-site design.
- Use replicas in each branch for fast local reads.
- If branches must run offline, use MySQL Group Replication or InnoDB Cluster. Use globally unique keys (UUIDs, or `auto_increment_offset` per branch) so IDs never collide.

**What database recovery strategy would be appropriate?**
- Nightly full backups (`mysqldump --single-transaction` or Percona XtraBackup).
- Continuous binary logging for point-in-time recovery.
- An encrypted off-site or cloud copy of every backup.
- A hot standby replica for failover.
- Quarterly restore drills.
- Recovery targets: RPO of a few minutes (binary logs) and RTO under 1 hour (standby promotion). Patient care cannot wait for a slow restore.
