# DBMS Lab 02: Medicare General Hospital Database

Submission name: `DBMS_Lab02_Hospital_GroupNumber_BSCPE4-4`

## Run order (MySQL 8)

```sh
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_data.sql
mysql -u root -p -t < sql/03_queries.sql
mysql -u root -p -t < sql/04_transaction.sql
mysql -u root -p -t < sql/05_security.sql
mysql -u root -p -t < sql/06_advanced_branches.sql   # optional, section XVII; alters the schema
```

Run 01 to 05 for the section XIII expected results. 06 adds branches and EMR tables on top.

## Deliverables

| # | Deliverable | File |
|---|---|---|
| 1 | Business requirements analysis | `docs/01_requirements_analysis.md` |
| 2 | ERD | `docs/02_erd.md`, `docs/erd_core.png`, `docs/erd_extended.png` |
| 3 | Normalized schema | `docs/03_normalization.md` |
| 4 | Database creation script | `sql/01_schema.sql` |
| 5 | Sample data script | `sql/02_data.sql` |
| 6 | Query solutions | `sql/03_queries.sql` |
| 7 | Screenshots of results | phpMyAdmin screenshots in `submission/screenshots/`, `docs/07_sql_results_screenshots.md` (regenerate: `cd tools && node capture_phpmyadmin.mjs`) |
| 8 | Transaction demo | `sql/04_transaction.sql`, `docs/08_transaction.md` |
| 9 | Security proposal | `docs/09_security_proposal.md`, `sql/05_security.sql` |
| 10 | Management report | `docs/10_management_report.md` |
| — | Advanced challenge | `docs/11_advanced_challenge.md`, `sql/06_advanced_branches.sql` |

## PUP-branded DOCX/PDF

The written deliverables in `docs/` build onto the PUP CpE letterhead (`tools/pup_template.docx`):

```sh
python3 tools/build_docs.py   # needs pandoc and LibreOffice; PDFs go to submission/pdf/, DOCX to submission/docx/
```

Set `GROUP` and `MEMBERS` at the top of `tools/build_docs.py`, then rebuild.
