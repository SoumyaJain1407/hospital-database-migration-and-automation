
import csv
import mysql.connector
from datetime import datetime
from getpass import getpass

# CSV file path
CSV_FILE = "/Users/soumyajain/Downloads/hospital_data_10000_rows.csv"

# Connect to MySQL
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password=getpass("Enter MySQL password: "),
    database="hospital"
)

cursor = conn.cursor()

def value(row, column):
    v = row[column].strip()
    return v if v else None

def number(row, column):
    v = value(row, column)
    return int(v) if v is not None else None

def date_value(row, column, fmt):
    v = value(row, column)
    return datetime.strptime(v, fmt) if v else None

# Read CSV
with open(CSV_FILE, "r", newline="", encoding="utf-8-sig") as file:
    reader = csv.DictReader(file)
    rows = list(reader)

# Check that destination tables are empty
tables = [
    "departments", "doctors", "patients",
    "appointments", "prescriptions", "bills",
    "labreports"
]

for table in tables:
    cursor.execute(f"SELECT COUNT(*) FROM `{table}`")
    if cursor.fetchone()[0] != 0:
        raise Exception(
            f"{table} is not empty. Import stopped to prevent duplicates."
        )

try:
    # 1. Departments
    departments = [
        (number(r, "Departments.DepartmentID"),
         value(r, "Departments.Name"))
        for r in rows
        if value(r, "Departments.DepartmentID")
    ]

    cursor.executemany("""
        INSERT INTO departments (departmentid, name)
        VALUES (%s, %s)
    """, departments)

    # 2. Doctors
    doctors = [
        (
            number(r, "Doctors.DoctorID"),
            value(r, "Doctors.Name"),
            value(r, "Doctors.Specialization"),
            value(r, "Doctors.Role"),
            number(r, "Doctors.DepartmentID")
        )
        for r in rows
        if value(r, "Doctors.DoctorID")
    ]

    cursor.executemany("""
        INSERT INTO doctors
        (doctorid, name, specialization, role, departmentid)
        VALUES (%s, %s, %s, %s, %s)
    """, doctors)

    # 3. Patients
    patients = [
        (
            number(r, "Patients.PatientID"),
            value(r, "Patients.Name"),
            date_value(r, "Patients.DateOfBirth", "%d-%m-%Y"),
            value(r, "Patients.Gender"),
            value(r, "Patients.Phone")
        )
        for r in rows
        if value(r, "Patients.PatientID")
    ]

    cursor.executemany("""
        INSERT INTO patients
        (patientid, name, dateofbirth, gender, phone)
        VALUES (%s, %s, %s, %s, %s)
    """, patients)

    # 4. Appointments
    appointments = [
        (
            number(r, "Appointments.AppointmentID"),
            number(r, "Appointments.PatientID"),
            number(r, "Appointments.DoctorID"),
            date_value(
                r, "Appointments.AppointmentTime", "%d-%m-%Y %H:%M"
            ),
            value(r, "Appointments.Status")
        )
        for r in rows
        if value(r, "Appointments.AppointmentID")
    ]

    cursor.executemany("""
        INSERT INTO appointments
        (appointmentid, patientid, doctorid, appointmenttime, status)
        VALUES (%s, %s, %s, %s, %s)
    """, appointments)

    # 5. Prescriptions
    prescriptions = [
        (
            number(r, "Prescriptions.PrescriptionID"),
            number(r, "Prescriptions.AppointmentID"),
            value(r, "Prescriptions.Medication"),
            value(r, "Prescriptions.Dosage")
        )
        for r in rows
        if value(r, "Prescriptions.PrescriptionID")
    ]

    cursor.executemany("""
        INSERT INTO prescriptions
        (prescriptionid, appointmentid, medication, dosage)
        VALUES (%s, %s, %s, %s)
    """, prescriptions)

    # 6. Bills
    bills = [
        (
            number(r, "Bills.BillID"),
            number(r, "Bills.AppointmentID"),
            value(r, "Bills.Amount"),
            number(r, "Bills.Paid"),
            date_value(r, "Bills.BillDate", "%Y-%m-%d %H:%M:%S")
        )
        for r in rows
        if value(r, "Bills.BillID")
    ]

    cursor.executemany("""
        INSERT INTO bills
        (billid, appointmentid, amount, paid, billdate)
        VALUES (%s, %s, %s, %s, %s)
    """, bills)

    # 7. Lab Reports
    labreports = [
        (
            number(r, "LabReports.ReportID"),
            number(r, "LabReports.AppointmentID"),
            value(r, "LabReports.ReportData"),
            date_value(r, "LabReports.CreatedAt", "%Y-%m-%d %H:%M:%S")
        )
        for r in rows
        if value(r, "LabReports.ReportID")
    ]

    cursor.executemany("""
        INSERT INTO labreports
        (reportid, appointmentid, reportdata, createdat)
        VALUES (%s, %s, %s, %s)
    """, labreports)

    # Commit all insertions
    conn.commit()

    print("\nDATA IMPORT SUCCESSFUL!")
    print("--------------------------------")

    for table in tables:
        cursor.execute(f"SELECT COUNT(*) FROM `{table}`")
        print(f"{table}: {cursor.fetchone()[0]} records")

except Exception as e:
    conn.rollback()
    print("\nIMPORT FAILED:", e)
    print("All insertions have been rolled back.")

finally:
    cursor.close()
    conn.close()
