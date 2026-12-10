-- creating database
USE hospital;

-- creating department table
DROP TABLE IF EXISTS departments;
CREATE TABLE departments
(
    departmentid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

-- creating doctor table
DROP TABLE IF EXISTS doctors;
CREATE TABLE doctors
(
    doctorid INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50),
    specialization VARCHAR(100),
    role VARCHAR(50),
    departmentid INT,
    FOREIGN KEY (departmentid) REFERENCES departments(departmentid)
);

-- creating patient table
DROP TABLE IF EXISTS patients;
CREATE TABLE patients
(
    patientid int AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50),
    DateofBirth DATE,
    Gender VARCHAR(1),
    phone VARCHAR(15),
    CHECK (Gender IN('m','f','o'))
);

-- creating appointment table 
DROP TABLE IF EXISTS appointments;
CREATE TABLE APPOINTMENTS
(
    appointmentid INT AUTO_INCREMENT PRIMARY KEY,
    patientid INT,
    doctorid INT,
    appointmenttime DATETIME,
    status VARCHAR(50),
    FOREIGN KEY (patientid) REFERENCES patients(patientid),
    FOREIGN KEY (doctorid) REFERENCES doctors(doctorid),
    CHECK (status IN('Scheduled','Completed','Cancelled'))
);

-- creating prescription table  
DROP TABLE IF EXISTS presciptions;
CREATE TABLE prescriptions
(
    PRESCRIPTIONID INT AUTO_INCREMENT PRIMARY KEY,
    APPOINTMENTID INT,
    MEDICATION VARCHAR(100),
    DOSAGE VARCHAR(100),
    FOREIGN KEY (APPOINTMENTID) REFERENCES appointments(appointmentid)
);

-- creating bill table  
DROP TABLE IF EXISTS bills;
CREATE TABLE bills
(
    billid int AUTO_INCREMENT PRIMARY KEY,
    appointmentid INT,
    amount DECIMAL(10,2),
    paid TINYINT(1),
    billdate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointmentid) REFERENCES appointments(appointmentid)
);

-- creating lab report table 
DROP TABLE IF EXISTS labreports;
CREATE TABLE labreports
(
    reportid INT AUTO_INCREMENT PRIMARY KEY,
    appointmentid INT,
    reportdata TEXT,
    createdat DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointmentid) REFERENCES appointments(appointmentid)
);

-- data added into tables using python connector


-- point 4
DROP TRIGGER CHECK_NEW_APPOINTMENT
DELIMITER $$

CREATE TRIGGER CHECK_NEW_APPOINTMENT
BEFORE INSERT ON APPOINTMENTS
FOR EACH ROW
BEGIN
    IF NEW.APPOINTMENTTIME < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Appointment cannot be in the past.';
    END IF;

    IF EXISTS
    (
        SELECT * FROM APPOINTMENTS
        WHERE DOCTORID = NEW.DOCTORID AND
        APPOINTMENTTIME = NEW.APPOINTMENTTIME
        AND STATUS IN ('SCHEDULED')
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Doctor Already has an appointment at this time';
    END IF;
END $$

DELIMITER ;


INSERT INTO APPOINTMENTS
(appointmentid, patientid, doctorid, appointmenttime, status)
VALUES
(10000, 1, 1, '2025-06-25 10:00:00', 'Scheduled');


INSERT INTO APPOINTMENTS
(appointmentid, patientid, doctorid, appointmenttime, status)
VALUES
(10001, 1, 1, '2025-06-25 10:00:00', 'Scheduled');


INSERT INTO APPOINTMENTS
(appointmentid, patientid, doctorid, appointmenttime, status)
VALUES
(10002, 1, 1, '2025-05-25 10:00:00', 'Scheduled');



-- point 5

-- creating doc credentials TABLE
DROP TABLE IF EXISTS doctor_credentials;
CREATE TABLE doctor_credentials (
    doctor_id INT PRIMARY KEY,
    user_name VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctorid)
);



DROP PROCEDURE IF EXISTS VIEW_DOCTOR_DATA;

DELIMITER //

CREATE PROCEDURE VIEW_DOCTOR_DATA(
    IN INPUT_USERNAME VARCHAR(100),
    IN INPUT_PASSWORD VARCHAR(100)
)
BEGIN
    DECLARE DOC_ROLE VARCHAR(100);
    DECLARE DOC_DEPT INT;
    DECLARE DOC_ID INT;

    -- CHECK CREDENTIALS OF THE DOCTOR
    SELECT DOCTOR_ID INTO DOC_ID
    FROM DOCTOR_CREDENTIALS
    WHERE USER_NAME = INPUT_USERNAME
    AND `PASSWORD` = INPUT_PASSWORD;

    -- GET ROLE AND DEPARTMENT FROM DOCTORS TABLE
    SELECT `ROLE`, DEPARTMENTID
    INTO DOC_ROLE, DOC_DEPT
    FROM DOCTORS
    WHERE DOCTORID = DOC_ID;

    -- SHOW APPROPRIATE PATIENTS DATA
    IF DOC_ROLE = 'senior' THEN

        SELECT D.DOCTORID, P.Patientid, P.name, P.Gender,
               A.appointmenttime, PR.MEDICATION, LR.REPORTDATA
        FROM PATIENTS AS P
        INNER JOIN APPOINTMENTS AS A
            ON A.PATIENTID = P.PATIENTID
        JOIN DOCTORS D
            ON D.DOCTORID = A.DOCTORID
        LEFT JOIN prescriptions AS PR
            ON A.APPOINTMENTID = PR.APPOINTMENTID
        LEFT JOIN LABREPORTS AS LR
            ON A.APPOINTMENTID = LR.APPOINTMENTID
        WHERE D.DEPARTMENTID = DOC_DEPT;

    ELSE

        SELECT A.DOCTORID, P.Patientid, P.name, P.Gender,
               A.appointmenttime, PR.MEDICATION, LR.REPORTDATA
        FROM PATIENTS AS P
        INNER JOIN APPOINTMENTS AS A
            ON A.PATIENTID = P.PATIENTID
        LEFT JOIN prescriptions AS PR
            ON A.APPOINTMENTID = PR.APPOINTMENTID
        LEFT JOIN LABREPORTS AS LR
            ON A.APPOINTMENTID = LR.APPOINTMENTID
        WHERE A.DOCTORID = DOC_ID;

    END IF;
END//

DELIMITER ;


CALL VIEW_DOCTOR_DATA('doctor1','W3jzIANG');
CALL VIEW_DOCTOR_DATA('doctor4','icOpFSn0');

-- point 6


DELIMITER //

CREATE PROCEDURE SP_MONTHLYREVENUE(IN P_YEAR INT, IN P_MONTH INT)
BEGIN
    SELECT D1.NAME AS DEPARTMENT,
           SUM(B.AMOUNT) AS TOTAL_REVENUE
    FROM BILLS AS B
    INNER JOIN APPOINTMENTS AS A ON A.APPOINTMENTID=B.APPOINTMENTID
    INNER JOIN DOCTORS AS D ON A.DOCTORID=D.DOCTORID
    INNER JOIN DEPARTMENTS AS D1 ON D1.DEPARTMENTID=D.DEPARTMENTID
    WHERE MONTH(B.BILLDATE)=P_MONTH AND YEAR(B.BILLDATE)=P_YEAR
    GROUP BY D1.NAME;
END//

DELIMITER ;

CALL SP_MONTHLYREVENUE(2025, 5)
