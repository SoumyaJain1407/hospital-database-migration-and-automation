# Hospital Database Migration & Automation

A MySQL database project that imports hospital records from CSV files and applies database logic for appointment validation, doctor-specific data access, and monthly department revenue reporting.

## Features

- Relational tables for departments, doctors, patients, appointments, prescriptions, bills, lab reports, and doctor credentials.
- Python-based CSV imports into MySQL.
- `CHECK_NEW_APPOINTMENT` trigger to reject past appointments and check for an existing scheduled appointment for the same doctor and time.
- `VIEW_DOCTOR_DATA` procedure for role- and department-based access to appointment-linked patient information.
- `SP_MONTHLYREVENUE` procedure for monthly revenue totals by department.

## Technology

- Python
- MySQL
- MySQL Connector/Python
- CSV

## Repository Structure

```text
hospital-database-migration-and-automation/
├── import_doctor_credentials.py
├── import_hospital_data.py
├── project.sql
├── problem_statement.txt
├── requirements.txt
└── README.md
```

## Setup

### 1. Clone the repository

```bash
git clone https://github.com/SoumyaJain1407/hospital-database-migration-and-automation.git
cd hospital-database-migration-and-automation
```

### 2. Create a virtual environment and install dependencies

macOS / Linux:

```bash
python3 -m venv .venv
source .venv/bin/activate
```

Windows:

```powershell
py -m venv .venv
.venv\Scripts\activate
```

Install packages:

```bash
pip install -r requirements.txt
```

### 3. Create the database and run the SQL script

```sql
CREATE DATABASE hospital;
```

Select the `hospital` database, then execute `project.sql` in MySQL Workbench or another MySQL client.

**Note:** `project.sql` drops and recreates its tables. Back up existing data before running it again.

### 4. Configure the CSV files

The import scripts expect:

- `hospital_data_10000_rows.csv`
- `doctor_credentials.csv`

Update the `CSV_FILE` paths in the respective Python scripts to match where these files are stored on your computer. The scripts connect to MySQL on `localhost` using the `root` account and the `hospital` database.

### 5. Run the import scripts

```bash
python import_hospital_data.py
python import_doctor_credentials.py
```

Run the hospital data import before importing doctor credentials.

## Example SQL Calls

View doctor-specific data:

```sql
CALL VIEW_DOCTOR_DATA('doctor1', 'your_password');
```

Generate monthly department revenue:

```sql
CALL SP_MONTHLYREVENUE(2025, 5);
```

## Important Notes

- Update the hardcoded CSV paths and database connection settings before running the scripts on another machine.
- The current implementation stores doctor passwords as plain text. Use salted password hashing before any production deployment.
- The appointment trigger checks for conflicts, but production systems should also handle concurrent booking attempts transactionally.
- The SQL script includes sample appointments dated in 2025. Since the trigger rejects past appointments, update or remove those sample inserts before executing the script with current dates.
- MySQL 8.0.16 or later is recommended for the SQL features used in this project.
