
import csv
import mysql.connector

CSV_FILE = "/Users/soumyajain/Downloads/doctor_credentials.csv"

conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password=input("Enter MySQL password: "),
    database="hospital"
)

cursor = conn.cursor()

try:
    with open(CSV_FILE, "r", newline="", encoding="utf-8-sig") as file:
        reader = csv.DictReader(file)
        records = list(reader)

    credentials = []

    for record in records:
        credentials.append((
            int(record["doctor_id"]),
            record["user_name"],
            record["password"]
        ))

    cursor.executemany("""
        INSERT INTO doctor_credentials
        (doctor_id, user_name, password)
        VALUES (%s, %s, %s)
    """, credentials)

    conn.commit()

    print("Credentials imported successfully!")
    print("Records inserted:", cursor.rowcount)

except Exception as e:
    conn.rollback()
    print("Import failed:", e)

finally:
    cursor.close()
    conn.close()
