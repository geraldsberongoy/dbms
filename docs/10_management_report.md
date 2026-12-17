# Deliverable 10: Hospital Management Report
Medicare General Hospital: Hospital Management Database System  
Reporting period: 10–13 November 2026 (sample dataset)

## A. Executive Summary

MGH has replaced its separate spreadsheets and paper forms with a centralized MySQL database, `hospital_db`. It has six related tables: Departments, Patients, Doctors, Appointments, Consultations and Billing.

- Primary keys, foreign keys, UNIQUE and CHECK constraints block duplicate patients, double-booked doctors, orphan records and invalid statuses.
- Consultations and their bills are saved in one transaction, so a bill cannot go missing.
- Role-based access and views limit diagnoses to authorized physicians.

The figures below come from SQL queries on the live database (`sql/03_queries.sql`).

## B. Database Findings

| Metric | Result | Source query |
|---|---|---|
| Registered patients | 5 | `COUNT(*) FROM Patients` |
| Physicians / departments | 5 / 5 | `COUNT(*)` |
| Total appointments | 5 (4 Completed, 1 Scheduled) | `COUNT(*) ... WHERE AppointmentStatus` |
| Consultation records | 4 | `COUNT(*) FROM Consultations` |
| Total billed | PHP 7,000.00 | `SUM(TotalAmount)` |
| Paid | PHP 6,000.00 (85.7%) | Challenge 5 |
| Unpaid | PHP 1,000.00 (Pedro Garcia, Bill #3) | Challenge 6 |
| Highest single bill | PHP 2,500.00 (Carlo Mendoza, Orthopedics) | Challenge 10 |

**Finding 1: Patient base.** 5 patients are registered and all 5 have booked at least one appointment. Challenge 9 (LEFT JOIN) returns no rows, so there are no inactive registrations.

**Finding 2: Completion rate.** 4 of 5 appointments (80%) are completed. Each completed appointment has exactly one consultation and one bill, so no service was left unbilled.

**Finding 3: Physician workload.** Dr. Santos, Dr. Lim, Dr. Reyes and Dr. Tan each handled 1 completed appointment, a four-way tie (Challenge 7). Dr. Cruz (Internal Medicine) has 0 completed and 1 scheduled appointment.

**Finding 4: Revenue.** Paid revenue is PHP 6,000.00 of PHP 7,000.00 billed. The one outstanding bill is PHP 1,000.00 from Pediatrics (Pedro Garcia, 2026-11-11).

**Finding 5: Department utilization.** Cardiology, Neurology, Orthopedics and Pediatrics each have 1 completed appointment. Internal Medicine has 0 (Challenge 8).

**Finding 6: Revenue by department.** Orthopedics leads with PHP 2,500.00, then Neurology PHP 2,000.00, Cardiology PHP 1,500.00 and Pediatrics PHP 1,000.00, which is unpaid (`vw_department_summary`).

## C. Operational Recommendations

1. **Collect outstanding bills.** Follow up on Bill #3 (PHP 1,000.00). Add a `Payments` table (BillingID, amount, date, method) so partial payments are tracked and "Partially Paid" balances are computed, not typed in.
2. **Prevent overlapping appointments.** The UNIQUE constraint only blocks identical start times. Add a `DurationMinutes` column and a `BEFORE INSERT` trigger that rejects any appointment overlapping the doctor's existing time range.
3. **Track the scheduled Internal Medicine visit.** Remind Ana Reyes about her 2026-11-12 appointment. Mark no-shows as Cancelled so the completion rate stays accurate.
4. **Itemize services.** Add `Services` and `BillingItems` tables, so each bill lists consultations, laboratory tests and procedures. This directly addresses "services not reflected in bills".
5. **Index and back up.** Add indexes on `Appointments(PatientID)` and `Appointments(AppointmentDate)`. Schedule nightly backups with binary-log point-in-time recovery.

## D. Conclusion

The database turns scattered records into one consistent source of truth. Constraints and transactions remove duplicate, conflicting and incomplete records. JOIN and aggregate queries now produce workload, utilization and revenue figures in seconds, with no manual consolidation. Role-based security keeps diagnoses confidential. The schema also extends cleanly to multiple branches and electronic medical records (`sql/06_advanced_branches.sql`), so it can support MGH's planned growth.
