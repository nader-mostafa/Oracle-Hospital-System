# Hospital Patient Management System (Task 4)

Advanced Database course, Task 4. Oracle SQL and PL/SQL.

## What this project does

The project is a hospital database that runs patient admission, appointments, treatments,
discharge, patient warnings and the operational reports the hospital needs. The hospital rules are
enforced inside the database itself, by triggers, procedures, functions and transactions, so a
wrong admission, a double booking or a duplicated warning cannot be saved even if the application
forgets to check it. Every admission, discharge and status change is written to an audit trail, and
a database level trigger logs the creation of database users and role grants.

## Environment

| Item | Value |
|---|---|
| Database | Oracle Database 21c Express Edition (21.3.0.0.0) |
| Client | Oracle SQL Developer |
| Pluggable database | XEPDB1 (host localhost, port 1521) |
| Schema owner | USER1 (all tables, triggers, procedures and functions) |
| Supporting users | MANAGER (creates USER1 and USER2), USER2 (seed rows and the bonus session), SYS (instance and the first grants) |

The passwords in the script are lab passwords: Manager123, User1_123, User2_123. Change them if the
database is reachable from anywhere but your own machine.

## How to run

The whole project is one script: `sql/hospital_task4.sql`. Run it from top to bottom. Every step
starts with a header that says which user has to be connected:

```
-- --- s4-2  [run as USER1]
```

1. Connect as **SYS** (role SYSDBA, service XEPDB1) and run the steps marked `[run as SYS]` in
   sections 0 and 1. This checks the instance and creates MANAGER.
2. Connect as **MANAGER** and run the `[run as MANAGER]` steps in section 1. This creates USER1 and
   USER2 and gives USER1 its privileges.
3. Connect as **USER1** and run section 2. This creates the seven tables and the grants to USER2.
4. In section 3, run the first two steps as **USER2** (they write `user1.rooms` and `user1.patients`,
   because USER2 does not own the tables), then the rest of section 3 as **USER1**.
5. Connect as **USER1** and run sections 4 to 14 in order. Two exceptions: step s4-3 runs as **SYS**
   (it creates a role and a test user so the DDL trigger has something to log), and the second
   session in section 14 runs as **USER2** (the blocking demonstration).

Before you start, turn on DBMS Output in SQL Developer (View, DBMS Output, then the green plus on
the DBMS Output tab) or the report of section 10 will print nothing.

| Section | What it does | Main user |
|---|---|---|
| 0 | environment check (instance, container, NLS date format) | SYS |
| 1 | MANAGER, USER1, USER2 and their privileges | SYS, MANAGER |
| 2 | the seven tables and the grants to USER2 | USER1 |
| 3 | seed data: 5 rooms, 5 patients, 3 doctors, 6 appointments, 6 treatments | USER2, USER1 |
| 4 | Feature 1: database level DDL trigger | USER1, SYS |
| 5 | Feature 2: admission validation trigger | USER1 |
| 6 | Feature 5: room assignment trigger and trigger order | USER1 |
| 7 | Feature 3: appointment scheduling procedure | USER1 |
| 8 | Feature 4: treatment cost function | USER1 |
| 9 | Feature 6: discharge procedure | USER1 |
| 10 | Feature 7: performance report | USER1 |
| 11 | Feature 8: multi appointment cancellation | USER1 |
| 12 | Feature 9: warnings and Flagged status | USER1 |
| 13 | Feature 10: doctor patient count and bill status | USER1 |
| 14 | Bonus: blocker and waiting sessions | USER1, USER2 |

## Features

| # | Feature | Object | Section |
|---|---------|--------|---------|
| 1 | User management and DDL trigger | log_user_ddl | 1, 4 |
| 2 | Patient admission validation | validate_room_availability | 5 |
| 3 | Appointment scheduling | schedule_appointment | 7 |
| 4 | Treatment cost calculation | calculate_treatment_cost | 8 |
| 5 | Room assignment tracking | assign_room_on_admission | 6 |
| 6 | Discharge processing | discharge_patient | 9 |
| 7 | Hospital performance report | anonymous block | 10 |
| 8 | Multi appointment cancellation | anonymous block | 11 |
| 9 | Patient warnings and status update | issue_patient_warnings | 12 |
| 10 | Doctor patient count and bill status | get_doctor_patient_count, update_patient_status_by_bill | 13 |
| 11 | Blocker and waiting sessions (bonus) | two sessions, v$session | 14 |

## Folder structure

```
advanced-db-task4/
  README.md
  sql/
    hospital_task4.sql          the complete script, run from top to bottom
  screenshots/
    01-environment.png ... 19-feature10.png    the 19 screenshots used in the report
    extra/                                    other screenshots taken during the work
  docs/
    report.pdf                  the project report (15 sections, one per feature)
    erd.png                     entity relationship diagram
    screenshot-checklist.md     the 19 screenshots: what to run and what must be visible
    screenshot-checklist.pdf    the same checklist as a printable page
```

## Screenshots

`screenshots/` holds the 19 screenshots, named as they are used in the report:

| File | Shows |
|---|---|
| 01-environment.png | v$instance status OPEN, container XEPDB1, Oracle 21c banner |
| 02-users.png | dba_users: MANAGER, USER1, USER2 |
| 03-tables.png | user_tables: the seven tables, and DESC patients |
| 04-seed-data.png | row counts after the seed data: 5 rooms, 5 patients, 3 doctors, 6 appointments, 6 treatments |
| 05-ddl-trigger.png | audit_trail rows for CREATE USER and GRANT |
| 06-validation-pass.png | a Single admission accepted by the validation trigger |
| 07-validation-fail.png | ORA-20001 for an ICU admission and the count that stays 0 |
| 08-admission.png | patient 6 admitted with room 101, status and date filled by the trigger |
| 09-room-availability.png | room 101 availability at 0 and the ADMISSION row in audit_trail |
| 10-appointment-ok.png | the new Scheduled appointment and the doctor's hours after the booking |
| 11-appointment-fail.png | ORA-20012 for a slot the doctor does not have |
| 12-treatment-cost.png | the function output and patients.total_bill |
| 13-discharge.png | patient 4 discharged, room 301 availability back to 1, DISCHARGE row |
| 14-report.png | the DBMS Output performance report |
| 15-cancel-ok.png | appointments 4 and 5 Canceled |
| 16-cancel-rollback.png | the rollback message and appointments 1 and 3 unchanged |
| 17-warnings.png | three warnings for patient 2 and the Flagged status |
| 18-no-duplicates.png | the same warning count after a second run, duplicate_groups 0 |
| 19-feature10.png | doctor patient counts and the High-Value statuses |

The other screenshots taken during the work, including a few duplicates and the failed attempts,
are in `screenshots/extra/`.

## Documentation

- `docs/report.pdf`: the report, 15 sections. Section 1 is the introduction, section 2 the
  environment, section 3 the database design and the ERD, sections 4 to 13 are the features in the
  order the script creates them, section 14 is the bonus and section 15 is the conclusion.
- `docs/erd.png`: the seven tables, their columns, keys and the six foreign keys, exported from
  SQL Developer Data Modeler.
  `audit_trail` has no relationships, it is a log table.
- `docs/screenshot-checklist.md`: the 19 screenshots, the step to run for each one and what must be
  visible in the image.

## Team

- Nader Mostafa (team leader)
