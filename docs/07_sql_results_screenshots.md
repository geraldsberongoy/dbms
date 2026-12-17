# Deliverables 7 and 8: Screenshots of SQL Results

All scripts were executed through phpMyAdmin (SQL tab) connected to MySQL 8.4.

## phpMyAdmin Login

![](../submission/screenshots/00_login.png){width=100%}

**Figure 1.** phpMyAdmin login (server mgh-mysql)

![](../submission/screenshots/00_home.png){width=100%}

**Figure 2.** phpMyAdmin home after login

## 01_schema.sql: Database Creation (Task 4)

![](../submission/screenshots/01_schema_01.png){width=100%}

**Figure 3.** Deliverable 4: Database creation script (MySQL 8)

![](../submission/screenshots/01_schema_02.png){width=100%}

**Figure 4.** Enforces the design note: Billing.PatientID must match the consultation's appointment patient.

![](../submission/screenshots/01_schema_03_a.png){width=100%}

**Figure 5.** Verification (part 1 of 2)

![](../submission/screenshots/01_schema_03_b.png){width=100%}

**Figure 6.** Verification (part 2 of 2)

![](../submission/screenshots/01_schema_tables.png){width=100%}

**Figure 7.** hospital_db Structure tab: the six tables (SHOW TABLES)

![](../submission/screenshots/01_schema_structure_Departments.png){width=100%}

**Figure 8.** Departments table structure (DESCRIBE Departments)

![](../submission/screenshots/01_schema_structure_Patients.png){width=100%}

**Figure 9.** Patients table structure (DESCRIBE Patients)

![](../submission/screenshots/01_schema_structure_Doctors.png){width=100%}

**Figure 10.** Doctors table structure (DESCRIBE Doctors)

![](../submission/screenshots/01_schema_structure_Appointments.png){width=100%}

**Figure 11.** Appointments table structure (DESCRIBE Appointments)

![](../submission/screenshots/01_schema_structure_Consultations.png){width=100%}

**Figure 12.** Consultations table structure (DESCRIBE Consultations)

![](../submission/screenshots/01_schema_structure_Billing.png){width=100%}

**Figure 13.** Billing table structure (DESCRIBE Billing)

## 02_data.sql: Sample Data Insertion (Task 5)

![](../submission/screenshots/02_data_01.png){width=100%}

**Figure 14.** Deliverable 5: Sample data insertion script (all records fictional)

![](../submission/screenshots/02_data_browse_Departments.png){width=100%}

**Figure 15.** Browse Departments: inserted sample records

![](../submission/screenshots/02_data_browse_Patients.png){width=100%}

**Figure 16.** Browse Patients: inserted sample records

![](../submission/screenshots/02_data_browse_Doctors.png){width=100%}

**Figure 17.** Browse Doctors: inserted sample records

![](../submission/screenshots/02_data_browse_Appointments.png){width=100%}

**Figure 18.** Browse Appointments: inserted sample records

![](../submission/screenshots/02_data_browse_Consultations.png){width=100%}

**Figure 19.** Browse Consultations: inserted sample records

![](../submission/screenshots/02_data_browse_Billing.png){width=100%}

**Figure 20.** Browse Billing: inserted sample records

## 03_queries.sql: SQL Query Challenges (Task 6) and Management Report Metrics

![](../submission/screenshots/03_queries_01.png){width=100%}

**Figure 21.** Challenge 1: Patient Directory

![](../submission/screenshots/03_queries_02.png){width=100%}

**Figure 22.** Challenge 2: Physician Directory

![](../submission/screenshots/03_queries_03.png){width=100%}

**Figure 23.** Challenge 3: Appointment Schedule

![](../submission/screenshots/03_queries_04.png){width=100%}

**Figure 24.** Challenge 4: Completed Consultations

![](../submission/screenshots/03_queries_05.png){width=100%}

**Figure 25.** Challenge 5: Hospital Revenue (paid bills)

![](../submission/screenshots/03_queries_06.png){width=100%}

**Figure 26.** Challenge 6: Unpaid Patient Bills

![](../submission/screenshots/03_queries_07.png){width=100%}

**Figure 27.** Challenge 7: Physician Workload

![](../submission/screenshots/03_queries_08.png){width=100%}

**Figure 28.** Challenge 8: Department Utilization

![](../submission/screenshots/03_queries_09.png){width=100%}

**Figure 29.** Challenge 9: Patients Without Appointments

![](../submission/screenshots/03_queries_10.png){width=100%}

**Figure 30.** Challenge 10: Highest Billing Amount

![](../submission/screenshots/03_queries_11.png){width=100%}

**Figure 31.** Section XII / XIII: Management report metrics

## 04_transaction.sql: Transaction Management (Task 7)

![](../submission/screenshots/04_transaction_01.png){width=100%}

**Figure 32.** Part A: successful transaction (bill of 1,800) on a new completed appointment with no consultation.

![](../submission/screenshots/04_transaction_02.png){width=100%}

**Figure 33.** Part B1: procedure that records a consultation and its bill as one transaction, rolling back on any error.

![](../submission/screenshots/04_transaction_03.png){width=100%}

**Figure 34.** Part B2: failed transaction. The bill is negative, which violates CHECK (TotalAmount >= 0).

![](../submission/screenshots/04_transaction_04.png){width=100%}

**Figure 35.** Proof: no orphan consultation was left behind (expect 0).

![](../submission/screenshots/04_transaction_05.png){width=100%}

**Figure 36.** Part B3: the same call with a valid amount commits both rows.

![](../submission/screenshots/04_transaction_06.png){width=100%}

**Figure 37.** Cleanup: remove the demo rows so section XIII expected results still hold.

## 05_security.sql: Database Security (Task 8)

![](../submission/screenshots/05_security_01.png){width=100%}

**Figure 38.** Advanced requirement: schedule view with no diagnoses.

![](../submission/screenshots/05_security_02.png){width=100%}

**Figure 39.** Physicians see only their own patients' consultations.

![](../submission/screenshots/05_security_03.png){width=100%}

**Figure 40.** Billing view with no diagnosis.

![](../submission/screenshots/05_security_04_a.png){width=100%}

**Figure 41.** Aggregates only, no patient-level rows. (part 1 of 2)

![](../submission/screenshots/05_security_04_b.png){width=100%}

**Figure 42.** Aggregates only, no patient-level rows. (part 2 of 2)

![](../submission/screenshots/05_security_05.png){width=100%}

**Figure 43.** Sample accounts (fictional; change passwords before any real use).

![](../submission/screenshots/05_security_06.png){width=100%}

**Figure 44.** REVOKE example: receptionists may not edit doctor records.

![](../submission/screenshots/05_security_user_accounts.png){width=100%}

**Figure 45.** User accounts overview: role-based hospital accounts

## 06_advanced_branches.sql: Advanced Industry Challenge (Section XVII)

![](../submission/screenshots/06_advanced_branches_01.png){width=100%}

**Figure 46.** Section XVII: Hospital expansion and electronic medical records

![](../submission/screenshots/06_advanced_branches_02.png){width=100%}

**Figure 47.** Resolves doctors <-> branches many-to-many.

![](../submission/screenshots/06_advanced_branches_03.png){width=100%}

**Figure 48.** One central EMR per patient, shared by all branches.

![](../submission/screenshots/06_advanced_branches_04.png){width=100%}

**Figure 49.** Catalog of available tests.

![](../submission/screenshots/06_advanced_branches_05.png){width=100%}

**Figure 50.** Appointments and bills now belong to a branch.

![](../submission/screenshots/06_advanced_branches_06.png){width=100%}

**Figure 51.** Q1: All consultations across branches

![](../submission/screenshots/06_advanced_branches_07.png){width=100%}

**Figure 52.** Q2: Physicians assigned to multiple branches

![](../submission/screenshots/06_advanced_branches_08.png){width=100%}

**Figure 53.** Q3: Revenue per branch

![](../submission/screenshots/06_advanced_branches_09.png){width=100%}

**Figure 54.** Q4: One patient's consultation history (Juan Cruz, PatientID 1)

![](../submission/screenshots/06_advanced_branches_10.png){width=100%}

**Figure 55.** Q5: Departments with the highest consultation volume
