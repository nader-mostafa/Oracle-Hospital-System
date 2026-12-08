-- task 4, hospital patient management system
-- oracle 21c xe, sql developer, service XEPDB1
--
-- run the sections in order, top to bottom
-- every step header says who to connect as:
--   -- --- sN-M  [run as USER]
--
-- SYS      sections 0 and 1, plus one step in section 4
-- MANAGER  section 1
-- USER1    sections 2 to 14
-- USER2    the first two steps of section 3, and the second session in 14
--
-- user2 does not own the tables, so every table name in a user2 step
-- is written as user1.table_name
--

--
-- section 0 - environment check
--

-- --- s0-1  [run as SYS]
Name         : SYS_XEPDB1
Username     : sys
Password     : (your local SYS password)
Role         : SYSDBA
Hostname     : localhost
Port         : 1521
Service name : XEPDB1

-- --- s0-2  [run as SYS]
SELECT status FROM v$instance;

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS container_name FROM dual;

SELECT banner_full FROM v$version;

-- --- s0-3  [run as SYS]
SET SERVEROUTPUT ON SIZE UNLIMITED;

ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD HH24:MI';

-- --- s0-4  [run as SYS]
SHOW USER;

SELECT USER AS current_user FROM dual;

--
-- section 1 - users and privileges
--

-- --- s1-1  [run as SYS]
CREATE USER manager IDENTIFIED BY "Manager123";

GRANT CREATE SESSION TO manager;
GRANT CREATE USER, ALTER USER, DROP USER TO manager;
GRANT GRANT ANY PRIVILEGE TO manager WITH ADMIN OPTION;
GRANT CREATE ANY TRIGGER TO manager WITH ADMIN OPTION;
GRANT ADMINISTER DATABASE TRIGGER TO manager WITH ADMIN OPTION;
GRANT SELECT ON v_$session TO manager WITH GRANT OPTION;

-- --- s1-2  [run as MANAGER]
CREATE USER user1 IDENTIFIED BY "User1_123";
CREATE USER user2 IDENTIFIED BY "User2_123";

GRANT CREATE SESSION TO user1;
GRANT CREATE SESSION TO user2;

ALTER USER user1 QUOTA UNLIMITED ON USERS;

-- --- s1-3  [run as MANAGER]
GRANT CREATE TABLE, CREATE PROCEDURE, CREATE TRIGGER, CREATE VIEW, CREATE SEQUENCE TO user1;

GRANT CREATE ANY TRIGGER TO user1 WITH ADMIN OPTION;
GRANT ADMINISTER DATABASE TRIGGER TO user1 WITH ADMIN OPTION;

GRANT SELECT ON v_$session TO user1;
GRANT SELECT ON v_$session TO user2;

-- --- s1-4  [run as SYS]
SELECT username, account_status, created
  FROM dba_users
 WHERE username IN ('MANAGER', 'USER1', 'USER2')
 ORDER BY username;

--
-- section 2 - tables
--

-- --- s2-1  [run as USER1]
CREATE TABLE rooms (
  id           NUMBER       PRIMARY KEY,
  type         VARCHAR2(20) NOT NULL,
  capacity     NUMBER       NOT NULL,
  availability NUMBER       NOT NULL,
  CONSTRAINT rooms_type_ck     CHECK (type IN ('Single', 'Double', 'ICU', 'Suite')),
  CONSTRAINT rooms_capacity_ck CHECK (availability BETWEEN 0 AND capacity)
);

-- --- s2-2  [run as USER1]
CREATE TABLE patients (
  id             NUMBER        PRIMARY KEY,
  name           VARCHAR2(100) NOT NULL,
  date_of_birth  DATE,
  status         VARCHAR2(20)  DEFAULT 'Admitted',
  total_bill     NUMBER(10,2)  DEFAULT 0,
  room_type      VARCHAR2(20),
  room_id        NUMBER,
  admission_date DATE,
  discharge_date DATE,
  due_date       DATE,
  payment_status VARCHAR2(20)  DEFAULT 'Unpaid',
  CONSTRAINT patients_status_ck  CHECK (status IN ('Admitted', 'Discharged', 'Flagged', 'High-Value')),
  CONSTRAINT patients_payment_ck CHECK (payment_status IN ('Paid', 'Unpaid', 'Partial')),
  CONSTRAINT patients_room_fk    FOREIGN KEY (room_id) REFERENCES rooms (id)
);

-- --- s2-3  [run as USER1]
CREATE TABLE doctors (
  id              NUMBER        PRIMARY KEY,
  name            VARCHAR2(100) NOT NULL,
  specialty       VARCHAR2(50),
  available_hours VARCHAR2(400)
);

-- --- s2-4  [run as USER1]
CREATE TABLE appointments (
  id               NUMBER       PRIMARY KEY,
  patient_id       NUMBER       NOT NULL,
  doctor_id        NUMBER       NOT NULL,
  appointment_date DATE         NOT NULL,
  status           VARCHAR2(20) DEFAULT 'Scheduled',
  CONSTRAINT appointments_patient_fk FOREIGN KEY (patient_id) REFERENCES patients (id),
  CONSTRAINT appointments_doctor_fk  FOREIGN KEY (doctor_id)  REFERENCES doctors (id),
  CONSTRAINT appointments_status_ck  CHECK (status IN ('Scheduled', 'Completed', 'Canceled', 'Missed'))
);

CREATE TABLE treatments (
  id                    NUMBER       PRIMARY KEY,
  patient_id            NUMBER       NOT NULL,
  doctor_id             NUMBER       NOT NULL,
  treatment_description VARCHAR2(200),
  cost                  NUMBER(10,2) NOT NULL,
  CONSTRAINT treatments_patient_fk FOREIGN KEY (patient_id) REFERENCES patients (id),
  CONSTRAINT treatments_doctor_fk  FOREIGN KEY (doctor_id)  REFERENCES doctors (id)
);

-- --- s2-5  [run as USER1]
CREATE TABLE audit_trail (
  id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  table_name VARCHAR2(50),
  operation  VARCHAR2(50),
  old_data   VARCHAR2(400),
  new_data   VARCHAR2(400),
  timestamp  TIMESTAMP DEFAULT SYSTIMESTAMP
);

CREATE TABLE warnings (
  id             NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  patient_id     NUMBER       NOT NULL,
  warning_reason VARCHAR2(300),
  warning_date   DATE         DEFAULT SYSDATE,
  CONSTRAINT warnings_patient_fk FOREIGN KEY (patient_id) REFERENCES patients (id)
);

-- --- s2-6  [run as USER1]
GRANT SELECT, INSERT ON patients TO user2;
GRANT SELECT, INSERT, UPDATE ON rooms TO user2;
GRANT SELECT ON doctors      TO user2;
GRANT SELECT ON appointments TO user2;
GRANT SELECT ON treatments   TO user2;
GRANT SELECT ON audit_trail  TO user2;
GRANT SELECT ON warnings     TO user2;

-- --- s2-7  [run as USER1]
SELECT table_name FROM user_tables ORDER BY table_name;

DESC patients;

--
-- section 3 - seed data
--

-- --- s3-1  [run as USER2]
INSERT INTO user1.rooms (id, type, capacity, availability) VALUES (101, 'Single', 2, 1);
INSERT INTO user1.rooms (id, type, capacity, availability) VALUES (102, 'Single', 1, 0);
INSERT INTO user1.rooms (id, type, capacity, availability) VALUES (201, 'Double', 3, 2);
INSERT INTO user1.rooms (id, type, capacity, availability) VALUES (202, 'Double', 2, 2);
INSERT INTO user1.rooms (id, type, capacity, availability) VALUES (301, 'ICU',    1, 0);

COMMIT;

-- --- s3-2  [run as USER2]
INSERT INTO user1.patients (id, name, date_of_birth, status, total_bill, room_type, room_id, admission_date, discharge_date, due_date, payment_status)
VALUES (1, 'Ahmed Hassan', DATE '1990-04-12', 'Admitted', 1500, 'Single', 101, DATE '2026-11-28', NULL, DATE '2026-12-20', 'Unpaid');

INSERT INTO user1.patients (id, name, date_of_birth, status, total_bill, room_type, room_id, admission_date, discharge_date, due_date, payment_status)
VALUES (2, 'Mona Adel', DATE '1985-09-03', 'Admitted', 800, 'Double', 201, DATE '2026-11-30', NULL, DATE '2026-11-01', 'Unpaid');

INSERT INTO user1.patients (id, name, date_of_birth, status, total_bill, room_type, room_id, admission_date, discharge_date, due_date, payment_status)
VALUES (3, 'Karim Fouad', DATE '1998-01-22', 'Discharged', 700, 'Double', 202, DATE '2026-11-10', DATE '2026-11-15', DATE '2026-11-25', 'Paid');

INSERT INTO user1.patients (id, name, date_of_birth, status, total_bill, room_type, room_id, admission_date, discharge_date, due_date, payment_status)
VALUES (4, 'Sara Ibrahim', DATE '2001-06-17', 'Admitted', 0, 'ICU', 301, DATE '2026-12-01', NULL, DATE '2026-12-15', 'Unpaid');

INSERT INTO user1.patients (id, name, date_of_birth, status, total_bill, room_type, room_id, admission_date, discharge_date, due_date, payment_status)
VALUES (5, 'Omar Samir', DATE '1979-12-05', 'Admitted', 1500, 'Single', 102, DATE '2026-12-02', NULL, DATE '2026-12-25', 'Unpaid');

COMMIT;

-- --- s3-3  [run as USER1]
INSERT INTO doctors (id, name, specialty, available_hours)
VALUES (1, 'Dr. Hany Adel', 'Cardiology', 'MON 09:00,MON 10:00,TUE 09:00,WED 11:00');

INSERT INTO doctors (id, name, specialty, available_hours)
VALUES (2, 'Dr. Laila Mostafa', 'Orthopedics', 'SUN 10:00,SUN 11:00,MON 12:00');

INSERT INTO doctors (id, name, specialty, available_hours)
VALUES (3, 'Dr. Sherif Kamal', 'Neurology', 'TUE 13:00,TUE 14:00,THU 09:00');

COMMIT;

-- --- s3-4  [run as USER1]
INSERT INTO appointments (id, patient_id, doctor_id, appointment_date, status)
VALUES (1, 1, 1, DATE '2026-11-20' + INTERVAL '9' HOUR, 'Completed');

INSERT INTO appointments (id, patient_id, doctor_id, appointment_date, status)
VALUES (2, 2, 2, DATE '2026-11-22' + INTERVAL '10' HOUR, 'Missed');

INSERT INTO appointments (id, patient_id, doctor_id, appointment_date, status)
VALUES (3, 3, 3, DATE '2026-11-25' + INTERVAL '13' HOUR, 'Completed');

INSERT INTO appointments (id, patient_id, doctor_id, appointment_date, status)
VALUES (4, 1, 1, DATE '2026-12-08' + INTERVAL '9' HOUR, 'Scheduled');

INSERT INTO appointments (id, patient_id, doctor_id, appointment_date, status)
VALUES (5, 4, 3, DATE '2026-12-17' + INTERVAL '9' HOUR, 'Scheduled');

INSERT INTO appointments (id, patient_id, doctor_id, appointment_date, status)
VALUES (6, 2, 2, DATE '2026-11-29' + INTERVAL '10' HOUR, 'Missed');

COMMIT;

-- --- s3-5  [run as USER1]
INSERT INTO treatments (id, patient_id, doctor_id, treatment_description, cost)
VALUES (1, 1, 1, 'ECG and follow-up', 1200);

INSERT INTO treatments (id, patient_id, doctor_id, treatment_description, cost)
VALUES (2, 1, 1, 'Blood test', 300);

INSERT INTO treatments (id, patient_id, doctor_id, treatment_description, cost)
VALUES (3, 2, 2, 'Knee X-ray', 800);

INSERT INTO treatments (id, patient_id, doctor_id, treatment_description, cost)
VALUES (4, 3, 3, 'Physiotherapy session', 500);

INSERT INTO treatments (id, patient_id, doctor_id, treatment_description, cost)
VALUES (5, 3, 1, 'Consultation', 200);

INSERT INTO treatments (id, patient_id, doctor_id, treatment_description, cost)
VALUES (6, 5, 2, 'Fracture cast', 1500);

COMMIT;

-- --- s3-6  [run as USER1]
SELECT 'ROOMS' AS table_name, COUNT(*) AS rows_count FROM rooms
UNION ALL
SELECT 'PATIENTS', COUNT(*) FROM patients
UNION ALL
SELECT 'DOCTORS', COUNT(*) FROM doctors
UNION ALL
SELECT 'APPOINTMENTS', COUNT(*) FROM appointments
UNION ALL
SELECT 'TREATMENTS', COUNT(*) FROM treatments;

--
-- section 4 - feature 1, ddl trigger on create user and grant
--

-- --- s4-1  [run as USER1]
-- first the normal trigger: BEFORE INSERT ON patients, FOR EACH ROW
-- it runs once for every row that is inserted
-- the ddl trigger further down is different, it fires on statements

-- ddl trigger: AFTER CREATE OR GRANT ON DATABASE
-- it does not see rows, only the statement itself
-- the audit row is written after the statement succeeded

-- --- s4-2  [run as USER1]
CREATE OR REPLACE TRIGGER log_user_ddl
AFTER CREATE OR GRANT ON DATABASE
DECLARE
  v_sql_parts ora_name_list_t;
  v_sql_text  VARCHAR2(2000);
  v_operation VARCHAR2(50);
BEGIN
  IF ORA_SYSEVENT = 'CREATE' AND ORA_DICT_OBJ_TYPE = 'USER' THEN
    v_operation := 'CREATE USER';
  ELSIF ORA_SYSEVENT = 'GRANT' THEN
    v_operation := 'GRANT';
  ELSE
    RETURN;
  END IF;

  -- cap at 2000, a longer statement would raise ORA-06502
  FOR i IN 1 .. ORA_SQL_TXT(v_sql_parts) LOOP
    v_sql_text := SUBSTR(v_sql_text || v_sql_parts(i), 1, 2000);
  END LOOP;

  -- new_data is 400 chars, so the text is cut with SUBSTR
  -- otherwise a long statement fails with ORA-12899 and takes the ddl down
  INSERT INTO audit_trail (table_name, operation, old_data, new_data, timestamp)
  VALUES ('DBA_USERS', v_operation, NULL,
          SUBSTR('By: ' || ORA_LOGIN_USER ||
                 ' | Affected: ' || ORA_DICT_OBJ_NAME ||
                 ' | Statement: ' || v_sql_text, 1, 400),
          SYSTIMESTAMP);
END;
/

-- --- s4-3  [run as SYS]
CREATE ROLE read_only_role;

GRANT read_only_role TO user2;

CREATE USER demo_user IDENTIFIED BY "Demo_123";

GRANT CREATE SESSION TO demo_user;

-- --- s4-4  [run as USER1]
SELECT id, table_name, operation, new_data, timestamp
  FROM audit_trail
 ORDER BY id DESC
 FETCH FIRST 6 ROWS ONLY;

-- --- s4-5  [run as USER1]
SELECT trigger_name, status FROM user_triggers;

SHOW ERRORS TRIGGER log_user_ddl;

--
-- section 5 - feature 2, admission validation trigger
--

-- --- s5-1  [run as USER1]
CREATE OR REPLACE TRIGGER validate_room_availability
BEFORE INSERT ON patients
FOR EACH ROW
DECLARE
  v_free_beds NUMBER;
BEGIN
  SELECT COUNT(*)
    INTO v_free_beds
    FROM rooms
   WHERE type = :NEW.room_type
     AND availability > 0;

  IF v_free_beds = 0 THEN
    RAISE_APPLICATION_ERROR(-20001,
      'No available room of type ' || :NEW.room_type || '. Admission rejected.');
  END IF;
END;
/

-- --- s5-2  [run as USER1]
INSERT INTO patients (id, name, date_of_birth, status, room_type, admission_date)
VALUES (99, 'Test Patient', DATE '1995-05-05', 'Admitted', 'Single', SYSDATE);

SELECT id, name, room_type FROM patients WHERE id = 99;

ROLLBACK;

-- --- s5-3  [run as USER1]
INSERT INTO patients (id, name, date_of_birth, status, room_type, admission_date)
VALUES (98, 'Test ICU Patient', DATE '1995-05-05', 'Admitted', 'ICU', SYSDATE);

SELECT COUNT(*) AS should_be_zero FROM patients WHERE id = 98;

-- --- s5-4  [run as USER1]
-- with AFTER INSERT the row is written and then rejected
-- with BEFORE INSERT nothing is written when the rule fails

-- without FOR EACH ROW the trigger runs once per statement
-- and it cannot read :NEW.room_type
SELECT trigger_name, trigger_type, triggering_event, status
  FROM user_triggers
 WHERE table_name = 'PATIENTS';

--
-- section 6 - feature 5, room assignment trigger
--

-- --- s6-1  [run as USER1]
CREATE OR REPLACE TRIGGER assign_room_on_admission
BEFORE INSERT ON patients
FOR EACH ROW
FOLLOWS validate_room_availability
DECLARE
  v_room_id NUMBER;
BEGIN
  SELECT MIN(id)
    INTO v_room_id
    FROM rooms
   WHERE type = :NEW.room_type
     AND availability > 0;

  :NEW.room_id := v_room_id;

  UPDATE rooms
     SET availability = availability - 1
   WHERE id = v_room_id;

  IF :NEW.status IS NULL THEN
    :NEW.status := 'Admitted';
  END IF;

  IF :NEW.admission_date IS NULL THEN
    :NEW.admission_date := SYSDATE;
  END IF;

  INSERT INTO audit_trail (table_name, operation, old_data, new_data, timestamp)
  VALUES ('PATIENTS', 'ADMISSION', NULL,
          'Patient ' || :NEW.id || ' admitted to room ' || v_room_id ||
          ' (' || :NEW.room_type || ')',
          SYSTIMESTAMP);
END;
/

-- --- s6-2  [run as USER1]
INSERT INTO patients (id, name, date_of_birth, room_type, due_date, payment_status)
VALUES (6, 'Nour Adel', DATE '1993-08-14', 'Single', DATE '2026-12-30', 'Unpaid');

COMMIT;

SELECT id, name, status, room_type, room_id, admission_date
  FROM patients WHERE id = 6;

-- --- s6-3  [run as USER1]
SELECT id, type, capacity, availability FROM rooms WHERE id = 101;

SELECT id, operation, new_data, timestamp
  FROM audit_trail
 WHERE operation = 'ADMISSION'
 ORDER BY id DESC
 FETCH FIRST 3 ROWS ONLY;

-- --- s6-4  [run as USER1]
-- try an admission in a full room type, ICU here
INSERT INTO patients (id, name, date_of_birth, room_type)
VALUES (7, 'Blocked Patient', DATE '1990-01-01', 'ICU');

SELECT COUNT(*) AS still_zero FROM patients WHERE id = 7;

SELECT id, availability FROM rooms WHERE id = 301;

--
-- section 7 - feature 3, schedule_appointment
--

-- --- s7-1  [run as USER1]
-- available_hours is a comma separated list of slots
-- one slot is DAY HH24:MI, for example
-- MON 09:00,MON 10:00,TUE 09:00
-- a booking removes its slot and the list is rebuilt

SELECT id, name, available_hours FROM doctors;

-- --- s7-2  [run as USER1]
CREATE OR REPLACE PROCEDURE schedule_appointment (
  p_patient_id       IN NUMBER,
  p_doctor_id        IN NUMBER,
  p_appointment_date IN DATE
) AS
  v_available_hours VARCHAR2(400);
  v_slot            VARCHAR2(20);
  v_new_hours       VARCHAR2(400);
  v_patient_exists  NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_patient_exists FROM patients WHERE id = p_patient_id;
  IF v_patient_exists = 0 THEN
    RAISE_APPLICATION_ERROR(-20010, 'Patient ' || p_patient_id || ' does not exist.');
  END IF;

  BEGIN
    SELECT available_hours INTO v_available_hours FROM doctors WHERE id = p_doctor_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20011, 'Doctor ' || p_doctor_id || ' does not exist.');
  END;

  v_slot := TRIM(TO_CHAR(p_appointment_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH'))
            || ' ' || TO_CHAR(p_appointment_date, 'HH24:MI');

  IF INSTR(',' || v_available_hours || ',', ',' || v_slot || ',') = 0 THEN
    RAISE_APPLICATION_ERROR(-20012,
      'Doctor ' || p_doctor_id || ' is not available at ' || v_slot || '.');
  END IF;

  v_new_hours := TRIM(BOTH ',' FROM
                   REPLACE(',' || v_available_hours || ',', ',' || v_slot || ',', ','));

  INSERT INTO appointments (id, patient_id, doctor_id, appointment_date, status)
  VALUES ((SELECT NVL(MAX(id), 0) + 1 FROM appointments),
          p_patient_id, p_doctor_id, p_appointment_date, 'Scheduled');

  UPDATE doctors SET available_hours = v_new_hours WHERE id = p_doctor_id;

  COMMIT;
END;
/

-- --- s7-3  [run as USER1]
BEGIN
  schedule_appointment(6, 1, DATE '2026-12-07' + INTERVAL '10' HOUR);
END;
/

SELECT id, patient_id, doctor_id, appointment_date, status
  FROM appointments WHERE id = (SELECT MAX(id) FROM appointments);

SELECT id, available_hours FROM doctors WHERE id = 1;

-- --- s7-4  [run as USER1]
BEGIN
  schedule_appointment(6, 1, DATE '2026-12-07' + INTERVAL '15' HOUR);
END;
/

SELECT COUNT(*) AS should_be_one FROM appointments WHERE doctor_id = 1 AND status = 'Scheduled';

--
-- section 8 - feature 4, calculate_treatment_cost
--

-- --- s8-1  [run as USER1]
CREATE OR REPLACE FUNCTION calculate_treatment_cost (
  p_patient_id IN NUMBER
) RETURN NUMBER AS
  v_total NUMBER(10,2);
BEGIN
  SELECT NVL(SUM(cost), 0)
    INTO v_total
    FROM treatments
   WHERE patient_id = p_patient_id;

  UPDATE patients
     SET total_bill = v_total
   WHERE id = p_patient_id;

  RETURN v_total;
END;
/

-- --- s8-2  [run as USER1]
INSERT INTO treatments (id, patient_id, doctor_id, treatment_description, cost)
VALUES (7, 1, 1, 'MRI scan', 900);

DECLARE
  v_total NUMBER;
BEGIN
  v_total := calculate_treatment_cost(1);
  DBMS_OUTPUT.PUT_LINE('Patient 1 total: ' || v_total);
END;
/

SELECT id, name, total_bill FROM patients WHERE id = 1;

COMMIT;

-- --- s8-3  [run as USER1]
DECLARE
  v_total NUMBER;
BEGIN
  v_total := calculate_treatment_cost(4);
  DBMS_OUTPUT.PUT_LINE('Patient 4 total: ' || v_total);
END;
/

SELECT id, name, total_bill FROM patients WHERE id = 4;

-- --- s8-4  [run as USER1]
-- a function returns a value, a procedure returns it through OUT
-- that is why the total comes back as a value here

-- the function does DML, so calling it from a SELECT fails
-- SELECT calculate_treatment_cost(1) FROM dual;   -- ORA-14551

-- from PL/SQL it works
-- BEGIN DBMS_OUTPUT.PUT_LINE(calculate_treatment_cost(1)); END;

--
-- section 9 - feature 6, discharge_patient
--

-- --- s9-1  [run as USER1]
CREATE OR REPLACE PROCEDURE discharge_patient (
  p_patient_id     IN NUMBER,
  p_discharge_date IN DATE DEFAULT SYSDATE
) AS
  v_admission_date DATE;
  v_discharge_date DATE;
  v_room_id        NUMBER;
  v_old_status     VARCHAR2(20);
BEGIN
  BEGIN
    SELECT admission_date, discharge_date, room_id, status
      INTO v_admission_date, v_discharge_date, v_room_id, v_old_status
      FROM patients
     WHERE id = p_patient_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20020, 'Patient ' || p_patient_id || ' does not exist.');
  END;

  IF v_admission_date IS NULL OR v_discharge_date IS NOT NULL THEN
    RAISE_APPLICATION_ERROR(-20021,
      'Patient ' || p_patient_id || ' is not currently admitted.');
  END IF;

  UPDATE patients
     SET status = 'Discharged',
         discharge_date = p_discharge_date
   WHERE id = p_patient_id;

  IF v_room_id IS NOT NULL THEN
    UPDATE rooms
       SET availability = availability + 1
     WHERE id = v_room_id
       AND availability < capacity;
  END IF;

  INSERT INTO audit_trail (table_name, operation, old_data, new_data, timestamp)
  VALUES ('PATIENTS', 'DISCHARGE',
          'status=' || v_old_status || ', room_id=' || v_room_id,
          'status=Discharged, room_id=' || v_room_id ||
          ', discharge_date=' || TO_CHAR(p_discharge_date, 'YYYY-MM-DD'),
          SYSTIMESTAMP);

  COMMIT;
END;
/

-- --- s9-2  [run as USER1]
SELECT id, availability FROM rooms WHERE id = 301;

BEGIN
  discharge_patient(4, DATE '2026-12-05');
END;
/

SELECT id, name, status, admission_date, discharge_date FROM patients WHERE id = 4;

SELECT id, availability FROM rooms WHERE id = 301;

SELECT operation, old_data, new_data, timestamp
  FROM audit_trail
 WHERE operation = 'DISCHARGE'
 ORDER BY id DESC
 FETCH FIRST 2 ROWS ONLY;

-- --- s9-3  [run as USER1]
BEGIN
  discharge_patient(4);
END;
/

BEGIN
  discharge_patient(3);
END;
/

-- --- s9-4  [run as USER1]
SELECT id, name, status, admission_date, discharge_date
  FROM patients
 WHERE discharge_date IS NULL
 ORDER BY id;

--
-- section 10 - feature 7, performance report
--

-- --- s10-1  [run as USER1]
SET SERVEROUTPUT ON;

DECLARE
  v_admissions NUMBER := 0;
  v_discharges NUMBER := 0;
  v_avg_stay   NUMBER := 0;

  CURSOR c_admissions IS
    SELECT COUNT(*) AS total
      FROM patients
     WHERE admission_date IS NOT NULL;

  CURSOR c_discharges IS
    SELECT COUNT(*) AS total,
           AVG(discharge_date - admission_date) AS avg_stay
      FROM patients
     WHERE discharge_date IS NOT NULL;

  CURSOR c_top_doctors IS
    SELECT d.name, COUNT(t.id) AS treatment_count
      FROM doctors d
      JOIN treatments t ON t.doctor_id = d.id
     GROUP BY d.name
     ORDER BY treatment_count DESC
     FETCH FIRST 3 ROWS ONLY;
BEGIN
  OPEN c_admissions;
  FETCH c_admissions INTO v_admissions;
  CLOSE c_admissions;

  OPEN c_discharges;
  FETCH c_discharges INTO v_discharges, v_avg_stay;
  CLOSE c_discharges;

  DBMS_OUTPUT.PUT_LINE('===== HOSPITAL PERFORMANCE REPORT =====');
  DBMS_OUTPUT.PUT_LINE('Total admissions   : ' || v_admissions);
  DBMS_OUTPUT.PUT_LINE('Total discharges   : ' || v_discharges);
  DBMS_OUTPUT.PUT_LINE('Average stay (days): ' || ROUND(NVL(v_avg_stay, 0), 2));
  DBMS_OUTPUT.PUT_LINE('--- Top 3 doctors by treatments ---');

  FOR r IN c_top_doctors LOOP
    DBMS_OUTPUT.PUT_LINE(RPAD(r.name, 22) || ' ' || r.treatment_count || ' treatments');
  END LOOP;
END;
/

-- --- s10-2  [run as USER1]
-- explicit cursor: you open it, fetch, and close it yourself
-- cursor FOR loop: shorter, and it closes itself

SELECT COUNT(*) AS patients_with_admission FROM patients WHERE admission_date IS NOT NULL;

SELECT COUNT(*) AS patients_discharged FROM patients WHERE discharge_date IS NOT NULL;

-- --- s10-3  [run as USER1]
SELECT id, name, admission_date, discharge_date,
       discharge_date - admission_date AS stay_days
  FROM patients
 WHERE discharge_date IS NOT NULL
 ORDER BY id;

--
-- section 11 - feature 8, cancel several appointments
--

-- --- s11-1  [run as USER1]
SET SERVEROUTPUT ON;

DECLARE
  TYPE id_list IS TABLE OF NUMBER;
  v_ids      id_list := id_list(4, 5);
  v_status   VARCHAR2(20);
  v_canceled NUMBER := 0;
BEGIN
  FOR i IN 1 .. v_ids.COUNT LOOP
    SELECT status
      INTO v_status
      FROM appointments
     WHERE id = v_ids(i)
       FOR UPDATE;

    IF v_status <> 'Scheduled' THEN
      RAISE_APPLICATION_ERROR(-20030,
        'Appointment ' || v_ids(i) || ' is ' || v_status || ', cannot cancel.');
    END IF;

    UPDATE appointments
       SET status = 'Canceled'
     WHERE id = v_ids(i);

    v_canceled := v_canceled + 1;
  END LOOP;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('All ' || v_canceled || ' appointments canceled and committed.');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Rolled back: ' || SQLERRM);
END;
/

-- --- s11-2  [run as USER1]
SELECT id, patient_id, status FROM appointments WHERE id IN (4, 5) ORDER BY id;

-- --- s11-3  [run as USER1]
DECLARE
  TYPE id_list IS TABLE OF NUMBER;
  v_ids      id_list := id_list(1, 3);
  v_status   VARCHAR2(20);
  v_canceled NUMBER := 0;
BEGIN
  FOR i IN 1 .. v_ids.COUNT LOOP
    SELECT status INTO v_status FROM appointments WHERE id = v_ids(i) FOR UPDATE;

    IF v_status <> 'Scheduled' THEN
      RAISE_APPLICATION_ERROR(-20030,
        'Appointment ' || v_ids(i) || ' is ' || v_status || ', cannot cancel.');
    END IF;

    UPDATE appointments SET status = 'Canceled' WHERE id = v_ids(i);
    v_canceled := v_canceled + 1;
  END LOOP;

  COMMIT;
  DBMS_OUTPUT.PUT_LINE('All ' || v_canceled || ' appointments canceled and committed.');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Rolled back: ' || SQLERRM);
END;
/

SELECT id, status FROM appointments WHERE id IN (1, 3) ORDER BY id;

-- --- s11-4  [run as USER1]
-- COMMIT keeps everything, ROLLBACK undoes it
-- SAVEPOINT marks a point you can return to
-- here the whole loop is one transaction

-- no COMMIT inside the loop: all the cancellations or none
-- a failure in the middle rolls the whole set back

--
-- section 12 - feature 9, patient warnings
--

-- --- s12-1  [run as USER1]
CREATE OR REPLACE PROCEDURE issue_patient_warnings AS

  -- PL/SQL wants every declaration (cursors, variables) before any
  -- nested subprogram in the same block, otherwise PLS-00103
  CURSOR c_missed IS
    SELECT a.id AS appointment_id, a.patient_id, a.appointment_date
      FROM appointments a
     WHERE a.status = 'Missed';

  CURSOR c_overdue IS
    SELECT p.id AS patient_id, p.due_date
      FROM patients p
     WHERE p.payment_status <> 'Paid'
       AND p.due_date IS NOT NULL
       AND TRUNC(SYSDATE) > TRUNC(p.due_date);

  v_reason VARCHAR2(300);

  PROCEDURE check_flag (p_patient_id IN NUMBER) IS
    v_warning_count NUMBER;
    v_status        VARCHAR2(20);
  BEGIN
    SELECT COUNT(*) INTO v_warning_count
      FROM warnings WHERE patient_id = p_patient_id;

    IF v_warning_count >= 3 THEN
      SELECT status INTO v_status FROM patients WHERE id = p_patient_id;
      IF v_status <> 'Flagged' THEN
        UPDATE patients SET status = 'Flagged' WHERE id = p_patient_id;
        INSERT INTO audit_trail (table_name, operation, old_data, new_data, timestamp)
        VALUES ('PATIENTS', 'STATUS UPDATE',
                'id=' || p_patient_id || ', status=' || v_status,
                'id=' || p_patient_id || ', status=Flagged',
                SYSTIMESTAMP);
      END IF;
    END IF;
  END check_flag;

BEGIN
  FOR r IN c_missed LOOP
    v_reason := 'Missed appointment #' || r.appointment_id ||
                ' on ' || TO_CHAR(r.appointment_date, 'YYYY-MM-DD');

    INSERT INTO warnings (patient_id, warning_reason, warning_date)
    SELECT r.patient_id, v_reason, SYSDATE FROM dual
     WHERE NOT EXISTS (SELECT 1 FROM warnings w
                        WHERE w.patient_id = r.patient_id
                          AND w.warning_reason = v_reason);

    IF SQL%ROWCOUNT = 1 THEN
      INSERT INTO audit_trail (table_name, operation, old_data, new_data, timestamp)
      VALUES ('WARNINGS', 'INSERT', NULL,
              'patient=' || r.patient_id || ' | ' || v_reason, SYSTIMESTAMP);
    END IF;

    check_flag(r.patient_id);
  END LOOP;

  FOR r IN c_overdue LOOP
    v_reason := 'Overdue bill, due date ' || TO_CHAR(r.due_date, 'YYYY-MM-DD');

    INSERT INTO warnings (patient_id, warning_reason, warning_date)
    SELECT r.patient_id, v_reason, SYSDATE FROM dual
     WHERE NOT EXISTS (SELECT 1 FROM warnings w
                        WHERE w.patient_id = r.patient_id
                          AND w.warning_reason = v_reason);

    IF SQL%ROWCOUNT = 1 THEN
      INSERT INTO audit_trail (table_name, operation, old_data, new_data, timestamp)
      VALUES ('WARNINGS', 'INSERT', NULL,
              'patient=' || r.patient_id || ' | ' || v_reason, SYSTIMESTAMP);
    END IF;

    check_flag(r.patient_id);
  END LOOP;

  COMMIT;
END;
/

-- --- s12-2  [run as USER1]
BEGIN
  issue_patient_warnings;
END;
/

SELECT id, patient_id, warning_reason, warning_date FROM warnings ORDER BY id;

SELECT id, name, status FROM patients ORDER BY id;

-- --- s12-3  [run as USER1]
SELECT COUNT(*) AS warnings_before FROM warnings;

BEGIN
  issue_patient_warnings;
END;
/

SELECT COUNT(*) AS warnings_after FROM warnings;

SELECT COUNT(*) AS duplicate_groups FROM (
  SELECT patient_id, warning_reason, COUNT(*) c
    FROM warnings
   GROUP BY patient_id, warning_reason
  HAVING COUNT(*) > 1
);

-- --- s12-4  [run as USER1]
SELECT id, table_name, operation, old_data, new_data
  FROM audit_trail
 WHERE table_name IN ('WARNINGS', 'PATIENTS')
 ORDER BY id DESC
 FETCH FIRST 8 ROWS ONLY;

--
-- section 13 - feature 10, doctor count and bill status
--

-- --- s13-1  [run as USER1]
CREATE OR REPLACE FUNCTION get_doctor_patient_count (
  p_doctor_id IN NUMBER
) RETURN NUMBER AS
  v_count NUMBER;
BEGIN
  SELECT COUNT(DISTINCT patient_id)
    INTO v_count
    FROM treatments
   WHERE doctor_id = p_doctor_id;

  RETURN v_count;
END;
/

-- --- s13-2  [run as USER1]
CREATE OR REPLACE PROCEDURE update_patient_status_by_bill (
  p_threshold IN NUMBER
) AS
  CURSOR c_patients IS
    SELECT id, total_bill, status
      FROM patients
     WHERE total_bill > p_threshold;
BEGIN
  FOR r IN c_patients LOOP
    IF r.status <> 'Flagged' THEN
      UPDATE patients
         SET status = 'High-Value'
       WHERE id = r.id;

      INSERT INTO audit_trail (table_name, operation, old_data, new_data, timestamp)
      VALUES ('PATIENTS', 'STATUS UPDATE',
              'id=' || r.id || ', status=' || r.status || ', bill=' || r.total_bill,
              'id=' || r.id || ', status=High-Value, bill=' || r.total_bill,
              SYSTIMESTAMP);
    END IF;
  END LOOP;

  COMMIT;
END;
/

-- --- s13-3  [run as USER1]
SELECT d.id, d.name, get_doctor_patient_count(d.id) AS patient_count
  FROM doctors d
 ORDER BY d.id;

BEGIN
  update_patient_status_by_bill(600);
END;
/

SELECT id, name, total_bill, status FROM patients ORDER BY id;

-- --- s13-4  [run as USER1]
-- the order matters, the last update wins
-- Flagged is never overwritten by High-Value
-- High-Value is only set when the bill passes the threshold
-- everyone else keeps Admitted or Discharged

SELECT id, name, status, total_bill FROM patients WHERE status = 'Flagged';

--
-- section 14 - bonus, blocker and waiting sessions
--

-- --- s14-1  [run as USER1]
-- worksheet A: user1 / User1_123 / XEPDB1
-- worksheet B: user2 / User2_123 / XEPDB1

-- check the user and the session id in both worksheets:
SELECT USER AS current_user,
       SYS_CONTEXT('USERENV', 'SID') AS session_id
  FROM dual;

-- --- s14-2  [run as USER1]
-- worksheet A, user1 updates a room and does not commit
UPDATE user1.rooms SET availability = availability - 1 WHERE id = 201;

SELECT id, type, availability FROM rooms WHERE id = 201;

-- no COMMIT here on purpose, the lock has to stay

-- --- s14-3  [run as USER2]
-- worksheet B, the same row, this one waits
UPDATE user1.rooms SET availability = availability - 1 WHERE id = 201;

-- --- s14-4  [run as USER1]
-- worksheet A, or any session that can read v$session
SELECT sid,
       serial#,
       username,
       status,
       event,
       seconds_in_wait,
       blocking_session,
       blocking_session_status
  FROM v$session
 WHERE username IN ('USER1', 'USER2')
 ORDER BY sid;

-- --- s14-5  [run as USER1]
-- worksheet A, commit and release the lock
COMMIT;

-- back in worksheet B the waiting update goes through
-- then check the room count:
COMMIT;

-- --- s14-6  [run as USER1]
-- an update locks the row until the transaction ends
-- a second update on the same row waits, it does not fail
-- blocking_session tells you who holds the lock
-- commit or rollback releases it
-- this is the bonus demo, nothing else depends on it

SELECT sid, username, blocking_session, event
  FROM v$session
 WHERE blocking_session IS NOT NULL;

--
-- section 15 - delivery notes
--

-- --- s15-1  [run as USER1]
-- README header
--
-- Hospital Patient Management System (Task 4)
-- Advanced Database, Task 4
--
-- run the sections in order, top to bottom
-- every step header shows who to connect as
--
-- SYS      sections 0 and 1
-- MANAGER  section 1
-- USER1    sections 2 to 14
-- USER2    section 3 (first two steps) and section 14
--

-- section 0   environment check                  SYS
-- section 1   users and privileges               SYS, MANAGER
-- section 2   tables and grants to USER2         USER1
-- section 3   seed data                          USER2, USER1
-- section 4   feature 1, ddl trigger             USER1, SYS
-- section 5   feature 2, validation trigger      USER1
-- section 6   feature 5, room assignment         USER1
-- section 7   feature 3, schedule_appointment    USER1
-- section 8   feature 4, treatment cost          USER1
-- section 9   feature 6, discharge_patient       USER1
-- section 10  feature 7, performance report      USER1
-- section 11  feature 8, multi cancellation      USER1
-- section 12  feature 9, warnings                USER1
-- section 13  feature 10, count and bill status  USER1
-- section 14  bonus, blocker and waiting         USER1, USER2

-- --- s15-2  [run as USER1]
advanced-db-task4/
  sql/
    hospital_task4.sql
  screenshots/
    01-environment.png
    02-users.png
    03-tables.png
    ...
  docs/
    report.pdf
    erd.png
  README.md

-- --- s15-3  [run as USER1]
# Hospital Patient Management System (Task 4)

## What this project does
- One sentence about admissions, appointments, treatments, discharge.

## Environment
- Oracle Database 21c Express Edition
- SQL Developer 26.2
- Service name: XEPDB1

## How to run
Run the sections in order and switch to the user written in each step header.
1. Connect as SYS and run sections 0 and 1 (the steps marked SYS).
2. Connect as MANAGER and run the MANAGER steps in section 1.
3. Connect as USER1 and run section 2 (tables and the grants to USER2).
4. In section 3, run the first two steps as USER2 (rooms and patients, written as user1.rooms and user1.patients), then the rest as USER1.
5. Connect as USER1 and run sections 4 to 14. One step in section 4 runs as SYS, and one step in section 14 runs as USER2.

## Features
| # | Feature | Object | Section |
|---|---------|--------|---------|
| 1 | User management + DDL trigger | log_user_ddl | 1, 4 |
| 2 | Admission validation | validate_room_availability | 5 |
| 3 | Appointment scheduling | schedule_appointment | 7 |
| 4 | Treatment cost | calculate_treatment_cost | 8 |
| 5 | Room assignment | assign_room_on_admission | 6 |
| 6 | Discharge | discharge_patient | 9 |
| 7 | Performance report | anonymous block | 10 |
| 8 | Multi cancellation | anonymous block | 11 |
| 9 | Warnings | issue_patient_warnings | 12 |
| 10 | Doctor count + bill status | get_doctor_patient_count / update_patient_status_by_bill | 13 |
| 11 | Blocker and waiting | two sessions | 14 |

## Team
- Names and who did what.

-- --- s15-4  [run as USER1]
1. Introduction
2. Environment and setup (CDB/PDB, users)
3. Database design (tables, constraints, ERD)
4. Feature 1: user management and DDL trigger
   - what it does, the code, a screenshot of the audit rows
5. Feature 2: admission validation
6. Feature 5: room assignment and trigger order
7. Feature 3: appointment scheduling
8. Feature 4: treatment cost function
9. Feature 6: discharge processing
10. Feature 7: performance report (output screenshot)
11. Feature 8: multi cancellation (rollback proof)
12. Feature 9: warnings (no duplicates proof)
13. Feature 10: doctor count and bill status
14. Bonus: blocker and waiting (two sessions, v$session)
15. Conclusion and lessons learned

-- --- s15-5  [run as USER1]
PATIENTS.id        <-- APPOINTMENTS.patient_id
PATIENTS.id        <-- TREATMENTS.patient_id
PATIENTS.id        <-- WARNINGS.patient_id
DOCTORS.id         <-- APPOINTMENTS.doctor_id
DOCTORS.id         <-- TREATMENTS.doctor_id
ROOMS.id           <-- PATIENTS.room_id
AUDIT_TRAIL        (no foreign keys - log table)

-- --- s15-6  [run as USER1]
01-environment.png      v$instance OPEN + container XEPDB1
02-users.png            dba_users: MANAGER, USER1, USER2
03-tables.png           user_tables: 7 tables
04-seed-data.png        counts: 5 rooms, 5 patients, 3 doctors
05-ddl-trigger.png      audit_trail: CREATE USER + GRANT rows
06-validation-pass.png  insert of an available room type
07-validation-fail.png  ORA-20001 for ICU + count = 0
08-admission.png        new patient with room_id and status
09-room-availability.png rooms.availability decreased
10-appointment-ok.png   new Scheduled appointment + updated hours
11-appointment-fail.png ORA-20012 for unavailable slot
12-treatment-cost.png   function output and total_bill
13-discharge.png        status Discharged + availability back
14-report.png           DBMS Output performance report
15-cancel-ok.png        two appointments Canceled
16-cancel-rollback.png  rollback message + statuses unchanged
17-warnings.png         three warnings + Flagged
18-no-duplicates.png    same count after rerun
19-feature10.png        doctor counts + High-Value statuses
20-blocker-waiting.png  two sessions + v$session blocking_session
21-commit-resume.png    waiting session completed after commit

-- --- s15-7  [run as USER1]
-- one script, runs from top to bottom
-- all tables live in USER1
-- 3 triggers: log_user_ddl, validate_room_availability, assign_room_on_admission
-- 4 procedures: schedule_appointment, discharge_patient,
--    issue_patient_warnings, update_patient_status_by_bill
-- 2 functions: calculate_treatment_cost, get_doctor_patient_count
-- audit_trail keeps CREATE USER, GRANT, ADMISSION, DISCHARGE,
--    WARNINGS and STATUS UPDATE
-- the bonus needs two sessions and v$session
-- delivery: README, report, ERD and the screenshots

SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_type IN ('TABLE', 'TRIGGER', 'PROCEDURE', 'FUNCTION')
 ORDER BY object_type, object_name;
