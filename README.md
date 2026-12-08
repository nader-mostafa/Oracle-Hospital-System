<div align="center">

# 🏥 Hospital Patient Management System

**A hospital database built in Oracle SQL and PL/SQL, where admissions, appointments, treatments, discharge and patient warnings all run through the database itself, so a rule the hospital depends on cannot be skipped by the application on top of it.**

<img alt="Oracle Database 21c XE" src="https://img.shields.io/badge/Oracle_Database-21c_XE-F80000?style=for-the-badge&logo=oracle&logoColor=white"> <img alt="PL/SQL" src="https://img.shields.io/badge/Language-PL%2FSQL-C74634?style=for-the-badge&logo=oracle&logoColor=white"> <img alt="SQL Developer" src="https://img.shields.io/badge/IDE-SQL_Developer-2E7D32?style=for-the-badge"> <img alt="Container XEPDB1" src="https://img.shields.io/badge/Container-XEPDB1-1F6FEB?style=for-the-badge"> <img alt="Schema USER1" src="https://img.shields.io/badge/Schema-USER1-6E40C9?style=for-the-badge">

<img alt="features 11 of 11" src="https://img.shields.io/badge/features-11_of_11-brightgreen?style=flat-square"> <img alt="bonus done" src="https://img.shields.io/badge/bonus-done-brightgreen?style=flat-square"> <img alt="report 13 pages" src="https://img.shields.io/badge/report-13_pages-blue?style=flat-square"> <img alt="screenshots 19 of 19" src="https://img.shields.io/badge/screenshots-19_of_19-blue?style=flat-square"> <img alt="explainer 12 videos" src="https://img.shields.io/badge/explainer-12_videos-8957e5?style=flat-square"> <img alt="status complete" src="https://img.shields.io/badge/status-complete-brightgreen?style=flat-square">

**Advanced Database course, Task 4**

</div>

---

## 📋 Table of contents

- [What this project does](#-what-this-project-does)
- [Architecture](#-architecture)
- [Repository structure](#-repository-structure)
- [How to run](#-how-to-run)
- [Expected results](#-expected-results)
- [Screenshots](#-screenshots)
- [Status](#-status)
- [Explain it](#-explain-it)
- [Notes](#-notes)

---

## 🎯 What this project does

The hospital needs **five things** from its data: admit a patient into a room of the type they asked for, book an appointment in a slot the doctor actually works, price the treatment, discharge the patient and give the room back, and keep a record of patients who break the rules. Each of those is enforced by a **trigger, a procedure or a function**, and every change that matters is written to `audit_trail`.

Feature numbers below are the ones on the task sheet. The script does not run them in that order: it follows the delivery notes, so **feature 5 (section 6) comes before feature 3 (section 7)**. The last column gives the step header and the line it starts on in `sql/hospital_task4.sql`.

| # | Feature | Object | Where it runs |
|---|---|---|---|
| 1 | User management and DDL audit | `log_user_ddl` (trigger) | `s4-2`, line 288 |
| 2 | Admission validation | `validate_room_availability` (trigger) | `s5-1`, line 344 |
| 3 | Appointment scheduling | `schedule_appointment` (procedure) | `s7-1`, line 459 |
| 4 | Treatment cost | `calculate_treatment_cost` (function) | `s8-1`, line 534 |
| 5 | Room assignment and trigger order | `assign_room_on_admission` (trigger) | `s6-1`, line 392 |
| 6 | Discharge processing | `discharge_patient` (procedure) | `s9-1`, line 594 |
| 7 | Hospital performance report | anonymous block | `s10-1`, line 681 |
| 8 | Multiple appointment cancellation | anonymous block | `s11-1`, line 747 |
| 9 | Patient warnings | `issue_patient_warnings` (procedure) | `s12-1`, line 829 |
| 10 | Doctor patient count and bill status | `get_doctor_patient_count` (function), `update_patient_status_by_bill` (procedure) | `s13-1`, line 948 |
| 11 | Blocker and waiting sessions (bonus) | two sessions, `v$session` | `s14-2`, line 1023 |

What the database holds: **7 tables, 6 foreign keys, 3 triggers, 4 procedures and 2 functions**, all owned by `USER1`.

---

## 🧱 Architecture

![Entity relationship diagram](docs/erd.png)

Seven tables. `rooms` and `patients` are the **core**, `doctors` feeds appointments and treatments, `appointments` and `treatments` are the **two many-side tables**, `warnings` records what a patient did wrong, and `audit_trail` is the **log**.

| Table | What it is there for |
|---|---|
| `rooms` | one of the two core tables |
| `patients` | the other core table |
| `doctors` | feeds appointments and treatments |
| `appointments` | one of the two many-side tables |
| `treatments` | the other many-side table |
| `warnings` | records what a patient did wrong |
| `audit_trail` | the log |

**Six foreign keys** point at `rooms`, `patients` and `doctors`. `audit_trail` deliberately has none: it has to keep describing rows that may later be deleted, so it stores readable text and nothing that can break when the data changes.

Two rules live in the design rather than in code: `rooms.availability` is a count of free beds, not a yes or no flag, and `patients` keeps both `room_type` (what the patient asked for) and `room_id` (what the trigger assigned).

---

## 📁 Repository structure

```text
Oracle-Hospital-System/
├── README.md                       this file
├── sql/
│   └── hospital_task4.sql          the whole project in one script, 1219 lines
├── docs/
│   ├── report.pdf                  the report, 13 pages, 15 sections
│   ├── erd.png                     the entity relationship diagram
│   ├── screenshot-checklist.md     the 19 screenshots and what each one must show
│   └── screenshot-checklist.pdf    the same checklist as a one page sheet
└── screenshots/
    ├── 01-environment.png
    ├── ...
    ├── 19-feature10.png            the 19 screenshots used in the report
    └── extra/                      22 other screenshots, including the failed attempts
```

The same list, with what each part is for:

| Path | What it is |
|---|---|
| `sql/hospital_task4.sql` | the whole project in one script, 1219 lines, run from top to bottom |
| `docs/report.pdf` | the report, 13 pages, 15 sections: environment, design, the ten features, the bonus and the conclusion |
| `docs/erd.png` | the entity relationship diagram, exported from SQL Developer Data Modeler |
| `docs/screenshot-checklist.md` | the 19 screenshots, the step that produces each one and what has to be visible |
| `docs/screenshot-checklist.pdf` | the same checklist as a one page sheet |
| `screenshots/` | the 19 screenshots used in the report, named `01-environment.png` to `19-feature10.png` |
| `screenshots/extra/` | 22 other screenshots taken during the work, including the attempts that failed |
| `README.md` | this file |

---

## 🚀 How to run

The whole project is **one script**: `sql/hospital_task4.sql`. Run it from top to bottom. Every step starts with a header that says which user has to be connected:

```sql
-- --- s4-2  [run as USER1]
```

1. **SYS**, role `SYSDBA`, service `XEPDB1` on `localhost:1521`. Run the `[run as SYS]` steps of sections 0 and 1. Section 0 checks the instance and the container, section 1 creates `MANAGER`.
2. **MANAGER**. Run `s1-2` and `s1-3`. They create `USER1` and `USER2` and give `USER1` the privileges it needs.
3. **SYS** again for `s1-4`, which lists the three users and their status.
4. **USER1**. Run section 2: the seven tables, the constraints and the grants to `USER2`.
5. **USER2**. Run `s3-1` and `s3-2` only. They fill `rooms` and `patients`, and because `USER2` does not own those tables the names are written as `user1.rooms` and `user1.patients`.
6. **USER1**. Run the rest of section 3, then sections 4 to 14 in order. Two exceptions: `s4-3` runs as **SYS** (it creates a role and a test user so the DDL trigger has something to log), and `s14-3` runs as **USER2** in a second worksheet.
7. Section 15 is the delivery notes. It documents the run, the folder, the README and the checklist; there is nothing to execute there.

Before you start, turn on **DBMS Output** in SQL Developer: View, DBMS Output, then the green plus on the DBMS Output tab. Without it the report in section 10 prints nothing.

---

## ✅ Expected results

| Step | What you should see |
|---|---|
| `s0-2` | instance status `OPEN`, container `XEPDB1`, Oracle 21c banner |
| `s1-4` | `MANAGER`, `USER1` and `USER2` with `account_status` `OPEN` |
| `s2-7` | seven tables in `user_tables`, and the columns of `patients` |
| `s3-6` | 5 rooms, 5 patients, 3 doctors, 6 appointments, 6 treatments |
| `s4-4` | two rows in `audit_trail`: `CREATE USER` and `GRANT` |
| `s5-2` | a Single admission accepted, then rolled back |
| `s5-3` | `ORA-20001` for the ICU admission, patient 98 not created, room 301 still at 0 |
| `s6-2` | patient 6 placed in room 101, status `Admitted`, date filled by the trigger |
| `s6-4` | the ICU attempt fails on a full room type |
| `s7-3` | appointment 7 `Scheduled`, and `MON 10:00` gone from doctor 1's hours |
| `s7-4` | `ORA-20012` for a slot the doctor does not have, and 2 Scheduled appointments for doctor 1 |
| `s8-2` | total 2400 in DBMS Output, and `patients.total_bill` at 2400 |
| `s9-2` | room 301 availability back to 1, patient 4 `Discharged`, a `DISCHARGE` row in the log |
| `s10-1` | 6 admissions, 2 discharges, an average stay of 4.5 days, and the three doctors at 2, 2 and 1 treatments |
| `s11-1` | appointments 4 and 5 `Canceled`, one commit message |
| `s11-3` | `ORA-20030`, and appointments 1 and 3 still `Completed` |
| `s12-2` | three warnings for patient 2, status `Flagged` |
| `s12-3` | the same three warnings after a second run, 0 duplicate groups |
| `s13-3` | counts 2, 2 and 1, and `High-Value` on patients 1, 3 and 5 while patient 2 stays `Flagged` |
| `s14-2` to `s14-6` | `USER2` waiting with `blocking_session` pointing at `USER1`, the update finishing after the commit, room 201 left at 0 |

---

## 📸 Screenshots

All 19 are in `screenshots/`. Each one is named after the step it proves.

<p align="center">
  <img src="screenshots/01-environment.png" alt="01 environment" height="150">
  <img src="screenshots/02-users.png" alt="02 users" height="150">
  <img src="screenshots/03-tables.png" alt="03 tables" height="150">
  <img src="screenshots/04-seed-data.png" alt="04 seed data" height="150">
</p>

<p align="center">
  <img src="screenshots/05-ddl-trigger.png" alt="05 ddl trigger" height="150">
  <img src="screenshots/06-validation-pass.png" alt="06 validation pass" height="150">
  <img src="screenshots/07-validation-fail.png" alt="07 validation fail" height="150">
  <img src="screenshots/08-admission.png" alt="08 admission" height="150">
</p>

<p align="center">
  <img src="screenshots/09-room-availability.png" alt="09 room availability" height="150">
  <img src="screenshots/10-appointment-ok.png" alt="10 appointment ok" height="150">
  <img src="screenshots/11-appointment-fail.png" alt="11 appointment fail" height="150">
  <img src="screenshots/12-treatment-cost.png" alt="12 treatment cost" height="150">
</p>

<p align="center">
  <img src="screenshots/13-discharge.png" alt="13 discharge" height="150">
  <img src="screenshots/14-report.png" alt="14 report" height="150">
  <img src="screenshots/15-cancel-ok.png" alt="15 cancel ok" height="150">
  <img src="screenshots/16-cancel-rollback.png" alt="16 cancel rollback" height="150">
</p>

<p align="center">
  <img src="screenshots/17-warnings.png" alt="17 warnings" height="150">
  <img src="screenshots/18-no-duplicates.png" alt="18 no duplicates" height="150">
  <img src="screenshots/19-feature10.png" alt="19 feature10" height="150">
</p>

| File | What it proves |
|---|---|
| `01-environment.png` | the instance is open, the container is `XEPDB1`, Oracle 21c |
| `02-users.png` | `MANAGER`, `USER1` and `USER2` exist and are open |
| `03-tables.png` | the seven tables and the shape of `patients` |
| `04-seed-data.png` | the seed counts: 5 rooms, 5 patients, 3 doctors, 6 appointments, 6 treatments |
| `05-ddl-trigger.png` | the DDL trigger logged `CREATE USER` and `GRANT` with readable text |
| `06-validation-pass.png` | a valid admission goes through |
| `07-validation-fail.png` | `ORA-20001`, and the rejected row is really gone |
| `08-admission.png` | the trigger assigned the room, the status and the date |
| `09-room-availability.png` | the bed count dropped and the admission was logged |
| `10-appointment-ok.png` | the booking saved and the slot removed from the doctor's hours |
| `11-appointment-fail.png` | `ORA-20012` for a slot that is not available |
| `12-treatment-cost.png` | the function total and the updated bill |
| `13-discharge.png` | the room came back, the patient is discharged, the log row exists |
| `14-report.png` | the whole performance report from DBMS Output |
| `15-cancel-ok.png` | two appointments cancelled in one transaction |
| `16-cancel-rollback.png` | the rollback kept the earlier appointments untouched |
| `17-warnings.png` | three warnings written and the patient flagged |
| `18-no-duplicates.png` | running the warnings step twice adds nothing |
| `19-feature10.png` | the doctor counts and the priority rule on the patient status |

`docs/screenshot-checklist.md` gives the exact step and the exact things that must be visible in each of them.

---

## 📊 Status

| Part | Where it stands |
|---|---|
| The 11 features from the task sheet | all done, including the bonus |
| Report | 13 pages, 15 sections |
| Screenshots | 19 of 19, plus 22 extra |
| Explainer site | 12 videos, published at [task4-explain.vercel.app](https://task4-explain.vercel.app) |

---

## 🎥 Explain it

[task4-explain.vercel.app](https://task4-explain.vercel.app) walks through the project from zero: **12 short videos** that go through the code line by line, in the same order as the step headers in the script.

---

## 📝 Notes

- Turn on DBMS Output before section 10, otherwise the report prints nothing.
- The bonus needs two worksheets open at the same time: A as `USER1`, B as `USER2`. The update in B has to name the table as `user1.rooms`; writing `rooms` gives `ORA-00904`.
- `USER2` never owns a table. Every statement in a `[run as USER2]` step names `user1.` in front of the table.
- The passwords in the script are lab passwords. Change them if the database is reachable from anywhere except your own machine.
- The line numbers in the feature table refer to `sql/hospital_task4.sql` as it is in this repository. Every step header (`-- --- sN-M`) is an anchor: the videos highlight lines by number, so keep the lines where they are when you edit the script.
