# Deliverable 9: Database Security Proposal

Script: `sql/05_security.sql`.

## 1. Access Control Policy

| Role (MySQL role) | Sample account | Allowed | Denied |
|---|---|---|---|
| Database Administrator (`r_dba`) | `mgh_dba` | ALL on `hospital_db.*`, WITH GRANT OPTION | none (all actions audited) |
| Physician (`r_physician`) | `doctor_<DoctorID>` | SELECT on `vw_my_consultations` (own patients only), `vw_appointment_schedule`; SELECT/INSERT/UPDATE on `Consultations` | Billing, Patients table edits, other doctors' consultation views |
| Receptionist (`r_receptionist`) | `mgh_reception` | SELECT/INSERT/UPDATE on `Patients`, `Appointments`; SELECT on `Doctors`, `Departments`, `vw_appointment_schedule` | `Consultations` (diagnoses), `Billing` |
| Billing Officer (`r_billing`) | `mgh_billing` | SELECT/INSERT/UPDATE on `Billing`; SELECT on `vw_billing` | Diagnoses and treatment notes |
| Hospital Manager (`r_manager`) | `mgh_manager` | SELECT on `vw_department_summary` (aggregates only) | All patient-level rows |

No role except the DBA has `DELETE`. Medical and financial records are corrected with an update, not erased.

## 2. Security Views

| View | Purpose |
|---|---|
| `vw_appointment_schedule` | **Advanced requirement.** Patient, doctor, department, date and status. No diagnosis or treatment columns. |
| `vw_my_consultations` | Row-level filter: `WHERE CONCAT('doctor_', DoctorID) = login name`. Dr. Santos (`doctor_1`) sees only Juan Cruz. |
| `vw_billing` | Billing data with patient name, no clinical data |
| `vw_department_summary` | Counts and totals per department for management |

## 3. Verified Behaviour

```
$ mysql -u doctor_1 -e "SELECT PatientName, Diagnosis FROM vw_my_consultations"
Juan Cruz | Hypertension            -- only Dr. Santos's own patient

$ mysql -u mgh_reception -e "SELECT Diagnosis FROM Consultations"
ERROR 1142 (42000): SELECT command denied to user 'mgh_reception'@'localhost' for table 'Consultations'
```

## 4. Questions

**Why should receptionists have restricted access to medical diagnoses?**
Their job is registration and scheduling, and a diagnosis is not needed for it. Diagnoses are sensitive personal information under the Philippine Data Privacy Act of 2012 (RA 10173). Every extra person with access is another leak risk.

**What is the principle of least privilege?**
Each user gets only the minimum permissions needed for their job, and nothing more. If an account is compromised or misused, the damage is limited to what that role could reach.

**How can database views improve security?**
A view exposes chosen columns (hiding diagnoses) and chosen rows (only a doctor's own patients). Users are granted access to the view and not the base table, so they cannot query around the restriction.

**What is the purpose of SQL GRANT and REVOKE?**
`GRANT` gives a user or role a privilege on an object, such as `GRANT SELECT ON Billing TO r_billing`. `REVOKE` removes it, as when an employee changes role or leaves. Assigning privileges to roles and roles to users means a policy change is made once.

**Why should hospitals maintain audit logs?**
- Accountability: who viewed or changed which patient record, and when.
- Detection of snooping or breaches.
- Legal and regulatory compliance (RA 10173 breach reporting).
- Forensic evidence when billing or clinical data is disputed.

In MySQL use the audit log plugin (Enterprise or Percona), or add triggers that write to an `AuditLog` table.

## 5. Additional Controls

- Enforce strong passwords and lock accounts after repeated failures (`FAILED_LOGIN_ATTEMPTS`, `PASSWORD_LOCK_TIME`).
- Require TLS for connections (`REQUIRE SSL`).
- Encrypt data at rest (InnoDB tablespace encryption) and encrypt backups.
- Run quarterly access reviews and revoke access immediately when staff leave.
