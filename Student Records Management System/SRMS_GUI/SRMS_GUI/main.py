import tkinter as tk
from tkinter import messagebox
from db import get_connection


# ===================== LOGIN =====================
def login():
    username = username_entry.get()
    password = password_entry.get()

    if username == "" or password == "":
        messagebox.showerror("Error", "Enter username and password")
        return

    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("EXEC sp_Login ?, ?", (username, password))
        row = cursor.fetchone()
        conn.close()

        if row:
            role = row[0]
            clearance = row[1]

            messagebox.showinfo(
                "Login Success",
                f"Role: {role}\nClearance Level: {clearance}"
            )

            root.withdraw()  # إخفاء شاشة Login

            if role == "Admin":
                open_admin()
            elif role == "Student":
                open_student(username)
            else:
                open_other(role)

        else:
            messagebox.showerror("Login Failed", "Invalid username or password")

    except Exception as e:
        messagebox.showerror("Error", str(e))


# ===================== ADMIN =====================
def open_admin():
    admin_window = tk.Toplevel()
    admin_window.title("Admin Dashboard")
    admin_window.geometry("400x300")

    tk.Label(
        admin_window,
        text="Admin Dashboard",
        font=("Arial", 16, "bold")
    ).pack(pady=20)

    tk.Button(admin_window, text="Manage Users", width=25).pack(pady=5)

    tk.Button(
        admin_window,
        text="Approve Role Requests",
        width=25,
        command=approve_requests
    ).pack(pady=5)

    tk.Button(admin_window, text="View Audit Logs", width=25).pack(pady=5)

    tk.Button(
        admin_window,
        text="Logout",
        width=25,
        command=lambda: logout(admin_window)
    ).pack(pady=20)


def approve_requests():
    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT TOP 1 RequestID, Username, RequestedRole
            FROM Role_Requests
            WHERE Status = 'Pending'
            ORDER BY RequestDate
        """)
        row = cursor.fetchone()

        if not row:
            messagebox.showinfo("Info", "No pending requests")
            conn.close()
            return

        request_id, username, requested_role = row

        decision = messagebox.askyesno(
            "Approve Request",
            f"Username: {username}\nRequested Role: {requested_role}\n\nApprove?"
        )

        if decision:
            cursor.execute("""
                UPDATE Users
                SET Role = ?
                WHERE Username = ?
            """, (requested_role, username))

            cursor.execute("""
                UPDATE Role_Requests
                SET Status = 'Approved'
                WHERE RequestID = ?
            """, (request_id,))

            messagebox.showinfo("Success", "Role approved successfully")

        else:
            cursor.execute("""
                UPDATE Role_Requests
                SET Status = 'Denied'
                WHERE RequestID = ?
            """, (request_id,))

            messagebox.showinfo("Info", "Request denied")

        conn.commit()
        conn.close()

    except Exception as e:
        messagebox.showerror("Error", str(e))


# ===================== STUDENT =====================
def open_student(username):
    student_window = tk.Toplevel()
    student_window.title("Student Dashboard")
    student_window.geometry("400x250")

    tk.Label(
        student_window,
        text=f"Welcome {username}",
        font=("Arial", 14, "bold")
    ).pack(pady=20)

    tk.Button(
        student_window,
        text="Request Role Upgrade",
        width=30,
        command=lambda: request_role(username)
    ).pack(pady=10)

    tk.Button(
        student_window,
        text="Logout",
        width=30,
        command=lambda: logout(student_window)
    ).pack(pady=20)


def request_role(username):
    req_window = tk.Toplevel()
    req_window.title("Request Role Upgrade")
    req_window.geometry("400x300")

    tk.Label(
        req_window,
        text="Request Role Upgrade",
        font=("Arial", 14, "bold")
    ).pack(pady=10)

    tk.Label(req_window, text="Requested Role").pack()
    role_var = tk.StringVar()
    tk.OptionMenu(req_window, role_var, "Instructor", "TA").pack(pady=5)

    tk.Label(req_window, text="Reason").pack()
    reason_text = tk.Text(req_window, height=4, width=40)
    reason_text.pack(pady=5)

    def submit_request():
        requested_role = role_var.get()
        reason = reason_text.get("1.0", tk.END).strip()

        if requested_role == "" or reason == "":
            messagebox.showerror("Error", "Fill all fields")
            return

        try:
            conn = get_connection()
            cursor = conn.cursor()

            cursor.execute("""
                INSERT INTO Role_Requests
                (Username, CurrentRole, RequestedRole, Reason)
                VALUES (?, 'Student', ?, ?)
            """, (username, requested_role, reason))

            conn.commit()
            conn.close()

            messagebox.showinfo(
                "Success",
                "Role request submitted successfully"
            )
            req_window.destroy()

        except Exception as e:
            messagebox.showerror("Error", str(e))

    tk.Button(
        req_window,
        text="Submit Request",
        command=submit_request
    ).pack(pady=15)


# ===================== OTHER ROLES =====================
def open_other(role):
    win = tk.Toplevel()
    win.title(f"{role} Dashboard")
    win.geometry("300x200")

    tk.Label(
        win,
        text=f"Welcome {role}",
        font=("Arial", 14)
    ).pack(pady=40)

    tk.Button(win, text="Logout", command=lambda: logout(win)).pack()


# ===================== LOGOUT =====================
def logout(window):
    window.destroy()
    root.deiconify()


# ===================== MAIN WINDOW =====================
root = tk.Tk()
root.title("SRMS Login")
root.geometry("300x200")

tk.Label(root, text="Username").pack(pady=5)
username_entry = tk.Entry(root)
username_entry.pack()

tk.Label(root, text="Password").pack(pady=5)
password_entry = tk.Entry(root, show="*")
password_entry.pack()

tk.Button(root, text="Login", command=login).pack(pady=10)

root.mainloop()

