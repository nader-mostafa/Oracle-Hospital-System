# Screenshot checklist

Task 4, Hospital Patient Management System. 19 screenshots, the step that produces each one, and what must be visible.

| # | File name | Step to run | What must be visible |
|---|---|---|---|
| 1 | `01-environment.png` | s0-2 as SYS | v$instance status OPEN, the container name XEPDB1 and the Oracle 21c version banner in the same result window. |
| 2 | `02-users.png` | s1-4 as SYS | dba_users with MANAGER, USER1 and USER2 and account_status OPEN for all three. |
| 3 | `03-tables.png` | s2-7 as USER1 | user_tables listing the seven tables, with the DESC patients output in the same window. |
| 4 | `04-seed-data.png` | s3-6 as USER1 | the UNION ALL count query: ROOMS 5, PATIENTS 5, DOCTORS 3, APPOINTMENTS 6, TREATMENTS 6. |
| 5 | `05-ddl-trigger.png` | s4-4 as USER1 (after s4-3 as SYS) | audit_trail rows with operation CREATE USER and GRANT, and new_data readable: By, Affected, Statement. |
| 6 | `06-validation-pass.png` | s5-2 as USER1 | the insert of patient 99 with room_type Single succeeding, the row visible in the select, then Rollback complete. |
| 7 | `07-validation-fail.png` | s5-3 as USER1 | the ORA-20001 error text for the ICU admission, the count of patient 98 at 0, and room 301 availability still 0. |
| 8 | `08-admission.png` | s6-2 as USER1 | patient 6 with room_id 101, status Admitted and an admission_date filled in by the trigger. |
| 9 | `09-room-availability.png` | s6-3 as USER1 | room 101 with availability 0 and the ADMISSION row in audit_trail naming room 101. |
| 10 | `10-appointment-ok.png` | s7-3 as USER1 | the new appointment id 7 with status Scheduled, and doctor 1's available_hours after the booking (MON 10:00 gone). |
| 11 | `11-appointment-fail.png` | s7-4 as USER1 | the ORA-20012 message naming the slot, and the count of Scheduled appointments for doctor 1 (the value is 2). |
| 12 | `12-treatment-cost.png` | s8-2 as USER1 | the DBMS Output line with the total (2400) and patients.total_bill for patient 1 updated to 2400. |
| 13 | `13-discharge.png` | s9-2 as USER1 | room 301 availability 1, patient 4 with status Discharged and a discharge date, and the DISCHARGE row in audit_trail. |
| 14 | `14-report.png` | s10-1 as USER1 (DBMS Output on) | the whole report: total admissions 6, total discharges 2, average stay 4.5 days, and the three doctor lines. |
| 15 | `15-cancel-ok.png` | s11-1 then s11-2 as USER1 | the message All 2 appointments canceled and committed, and appointments 4 and 5 with status Canceled. |
| 16 | `16-cancel-rollback.png` | s11-3 as USER1 | the message Rolled back: ORA-20030, appointment 1 is Completed, and appointments 1 and 3 still Completed. |
| 17 | `17-warnings.png` | s12-2 as USER1 | the three warning rows for patient 2 with their reasons, and the patients list showing patient 2 as Flagged. |
| 18 | `18-no-duplicates.png` | s12-3 as USER1 | warnings_before and warnings_after with the same number (3), and duplicate_groups at 0. |
| 19 | `19-feature10.png` | s13-3 as USER1 | the doctor patient counts (2, 2, 1) and the patients list with the High-Value statuses, patient 2 still Flagged. |

The 19 screenshots are in `screenshots/`, named as they are used in the report. The other screenshots
taken during the work, including duplicates and failed attempts, are in `screenshots/extra/`.

The bonus section runs two SQL Developer worksheets at the same time, one connected as USER1 and one
as USER2. Step s14-2 runs in the USER1 worksheet and is not committed, s14-3 runs in the USER2
worksheet and does not return, and s14-4 shows the blocker and the waiting session. The update in the
USER2 worksheet has to name the table as `user1.rooms`, because USER2 does not own it; writing `rooms`
gives ORA-00904.
