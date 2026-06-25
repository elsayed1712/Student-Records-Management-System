# 🎓 SRMS — Student Records Management System

A two-part project: a secured SQL Server database backend implementing multiple database security models, and a Python Tkinter desktop GUI that connects to it.

---

## 🏗️ Project Structure

SRMS/
├── SRMS-Project/
│   ├── Step1.sql
│   ├── Access Control (RBAC).sql
│   ├── Encryption.sql
│   ├── Multilevel Security.sql
│   ├── Inference Control-Flow Control.sql
│   ├── Part-B.sql
│   ├── Stored Procedure.sql
│   ├── task6-flow control.sql
│   └── SQLQuery*.sql
│
└── SRMS_GUI/
    ├── main.py
    └── db.py

---

## 🗄️ Database Schema

| Table | Description |
|-------|-------------|
| Users | Encrypted usernames, hashed passwords, roles, clearance levels |
| Student | Encrypted StudentID and Phone, personal info, clearance |
| Instructor | Instructor details and clearance level |
| Course | Course info with public and private descriptions |
| Grades | Encrypted grades per student per course |
| Attendance | Attendance records per student per course |
| Role_Requests | Pending / Approved / Denied role upgrade requests |

---

## 🛡️ Security Models

### 1. RBAC — Role-Based Access Control

| Role | Access |
|------|--------|
| GuestRole | View public courses only |
| StudentRole | View own data, submit role upgrade request |
| TARole | Manage attendance, submit role upgrade request |
| InstructorRole | View grades and student data |
| AdminRole | Full access — manage users, approve/deny requests |

- All direct table access DENIED to PUBLIC
- All data access goes through Stored Procedures only

### 2. MLS — Multi-Level Security (Bell-LaPadula)

| Table | Security Level |
|-------|---------------|
| Course | 1 — Unclassified |
| Student | 2 — Confidential |
| Grades | 3 — Secret |
| Attendance | 3 — Secret |

- No Read Up — users blocked from reading above clearance
- No Write Down — high-clearance users blocked from writing below their level

### 3. AES-256 Encryption

| Field | Protection |
|-------|-----------|
| StudentID | AES-256 |
| Phone | AES-256 |
| GradeValue | AES-256 |
| Username | AES-256 |
| PasswordHash | VARBINARY hash |

### 4. Inference Control
- Grade average queries blocked if group size < 3
- Prevents individual data leakage through statistical aggregation

### 5. Flow Control
- Attendance insertion blocked if user clearance < required level
- Prevents downward information flow

### 6. Role Upgrade Workflow
- Students and TAs submit role upgrade requests
- Admin reviews and approves or denies
- All changes logged in Role_Requests table

---

## 🖥️ Python GUI

Built with Tkinter, connected to SQL Server via pyodbc.

### Screens
- Login Screen — authenticates via sp_Login stored procedure
- Admin Dashboard — approve/deny role requests, manage users, view audit logs
- Student Dashboard — submit role upgrade request with reason
- Other Roles Dashboard — basic welcome screen with logout

---

## 🛠️ Tech Stack

![SQL Server](https://img.shields.io/badge/SQL_Server-CC2927?style=flat&logo=microsoftsqlserver&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.x-blue?logo=python)
![Tkinter](https://img.shields.io/badge/GUI-Tkinter-lightblue)

- Microsoft SQL Server — Database engine
- T-SQL — Stored procedures, roles, encryption
- Python 3 — GUI application
- Tkinter — Desktop interface
- pyodbc — Database connectivity

---

## 🚀 How to Run

### Backend
1. Open SSMS and run Step1.sql
2. Run scripts in order: RBAC → Encryption → MLS → Inference Control → Part-B

### Frontend
pip install pyodbc

Update SERVER name in db.py then:

python main.py

---

## 📌 Notes

- All security enforced at database level via stored procedures
- No direct table access allowed for any role
- AES keys opened and closed within each procedure
- GUI connects using Windows Trusted Authentication
