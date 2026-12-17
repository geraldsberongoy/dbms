# Deliverable 8: Transaction Demonstration

Script: `sql/04_transaction.sql`. Take screenshots of each result block.

## What the Script Does

1. Creates a test appointment: Ana Reyes with Dr. Cruz, status Completed, no consultation yet.
2. **Successful transaction:** `START TRANSACTION`, insert the consultation, insert the PHP 1,800 bill using `LAST_INSERT_ID()`, then `COMMIT`. Both rows exist.
3. **Failed transaction:** procedure `record_consultation_with_bill` runs the same two inserts. The bill amount is -1,800, so it violates `CHECK (TotalAmount >= 0)`. The `EXIT HANDLER` runs `ROLLBACK`.
4. **Proof:** the consultation count for that appointment is **0**. The consultation insert that had succeeded was undone, so no orphan row is left.
5. A retry with a valid amount commits both rows.
6. Cleanup removes the demo rows, so the section XIII expected results still hold.

## Results

| Step | Result |
|---|---|
| Successful transaction | ConsultationID 5 and BillingID 5, PHP 1,800.00, Unpaid |
| Failed transaction | `Transaction failed: rolled back` |
| Consultations for the failed appointment | 0 |
| Retry with a valid amount | `Transaction committed`, 1 consultation |

## Guide Questions

**Why should consultations and billing records be processed within a transaction?**
They form one business event. A consultation without its bill means lost revenue, the "services not reflected in bills" problem. A bill without a consultation charges for care that was never recorded. A transaction makes the pair all-or-nothing.

**What happens when billing insertion fails?**
The `EXIT HANDLER FOR SQLEXCEPTION` catches the error and issues `ROLLBACK`. The consultation insert from the same transaction is undone, and the database returns to its state before `START TRANSACTION`.

**How does ROLLBACK maintain database consistency?**
InnoDB records every change in the undo log until `COMMIT`. `ROLLBACK` replays the undo log, discarding all changes made in the transaction. Partial work never becomes visible or permanent.

**Explain the four ACID properties.**
- **Atomicity:** all statements in a transaction succeed, or none take effect.
- **Consistency:** a transaction moves the database from one valid state to another. PK, FK, CHECK and UNIQUE rules always hold.
- **Isolation:** concurrent transactions do not see each other's uncommitted changes. MySQL's default level is REPEATABLE READ.
- **Durability:** once committed, changes survive crashes and power loss (InnoDB redo log).

**What could happen if two employees simultaneously update the same record?**
- **Lost update:** both read a bill as Unpaid. One records a partial payment and the other records full payment, and the last write overwrites the first.
- **Dirty or inconsistent reads:** one employee reads data the other then changes.

Prevention: InnoDB row locks. Use `SELECT ... FOR UPDATE` inside a transaction to lock the row before changing it. Alternatively, use optimistic locking with a version column checked in the `UPDATE`'s `WHERE` clause.
