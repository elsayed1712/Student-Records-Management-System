import pyodbc

def get_connection():
    conn = pyodbc.connect(
        "DRIVER={SQL Server};"
        "SERVER=DESKTOP-I602EU4\\SQLEXPRESS;"
        "DATABASE=SRMS_DB;"
        "Trusted_Connection=yes;"
    )
    return conn


if __name__ == "__main__":
    try:
        conn = get_connection()
        print("Database connected successfully")
        conn.close()
    except Exception as e:
        print("Connection failed:", e)

