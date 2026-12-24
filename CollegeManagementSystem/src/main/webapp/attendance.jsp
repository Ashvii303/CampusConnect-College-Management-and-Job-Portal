
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Attendance" %>
<%@ page import="com.college.model.Student" %>
<%@ page import="com.college.model.Course" %>
<%@ page import="com.college.model.User" %>

<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;");
    }
%>

<%
    User loggedUser = (User) session.getAttribute("user");

    if (loggedUser == null || !"ADMIN".equals(loggedUser.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Attendance> records =
        (List<Attendance>) request.getAttribute("records");

    List<Student> students =
        (List<Student>) request.getAttribute("students");

    List<Course> courses =
        (List<Course>) request.getAttribute("courses");

    String status = request.getParameter("status");

    int totalRecords = records == null ? 0 : records.size();
    int presentCount = 0;
    int absentCount = 0;

    if (records != null) {
        for (Attendance a : records) {
            if ("PRESENT".equalsIgnoreCase(a.getAttendanceStatus())) {
                presentCount++;
            } else if ("ABSENT".equalsIgnoreCase(a.getAttendanceStatus())) {
                absentCount++;
            }
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Attendance Management | Campus+</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Arial, sans-serif;
    background: #f5f6fc;
    color: #25243a;
}

.layout {
    display: flex;
    min-height: 100vh;
}

.sidebar {
    width: 245px;
    background: #211b45;
    color: white;
    padding: 28px 18px;
    position: fixed;
    height: 100vh;
    top: 0;
    left: 0;
}

.brand {
    font-size: 25px;
    font-weight: 800;
    margin: 0 0 8px 10px;
}

.brand span {
    color: #a99aff;
}

.sidebar-subtitle {
    color: #aaa4ca;
    font-size: 12px;
    margin: 0 0 35px 10px;
}

.nav-label {
    color: #9189b6;
    font-size: 11px;
    font-weight: 700;
    letter-spacing: 1.5px;
    margin: 25px 10px 12px;
}

.nav-link {
    display: block;
    text-decoration: none;
    color: #d5d1e8;
    padding: 13px 14px;
    border-radius: 9px;
    margin-bottom: 6px;
    font-size: 14px;
    transition: .2s;
}

.nav-link:hover,
.nav-link.active {
    background: #51458d;
    color: white;
}

.main {
    margin-left: 245px;
    width: calc(100% - 245px);
    padding: 32px 38px;
}

.topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 30px;
}

.heading h1 {
    font-size: 28px;
    color: #272348;
    margin-bottom: 6px;
}

.heading p {
    color: #85839b;
    font-size: 14px;
}

.admin-chip {
    background: white;
    padding: 10px 17px;
    border-radius: 30px;
    color: #51458d;
    font-size: 13px;
    font-weight: 700;
    box-shadow: 0 3px 12px rgba(35, 25, 80, .06);
}

.stats {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 20px;
    margin-bottom: 25px;
}

.stat-card {
    background: white;
    padding: 23px;
    border-radius: 15px;
    box-shadow: 0 4px 18px rgba(35, 25, 80, .05);
    border: 1px solid #eeedf6;
}

.stat-card p {
    color: #85839b;
    font-size: 13px;
    margin-bottom: 12px;
}

.stat-card h2 {
    font-size: 29px;
    color: #29234f;
}

.stat-icon {
    float: right;
    width: 44px;
    height: 44px;
    display: grid;
    place-items: center;
    border-radius: 12px;
    background: #eeeaff;
    color: #5c4bb2;
    font-size: 11px;
    font-weight: 800;
}

.stat-icon.green {
    background: #e5f7ed;
    color: #218653;
}

.stat-icon.red {
    background: #ffebed;
    color: #c13d50;
}

.panel {
    background: white;
    border-radius: 15px;
    padding: 25px;
    margin-bottom: 25px;
    box-shadow: 0 4px 18px rgba(35, 25, 80, .05);
    border: 1px solid #eeedf6;
}

.panel-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 22px;
    gap: 12px;
}

.panel-header h2 {
    color: #29234f;
    font-size: 19px;
}

.panel-header p {
    color: #9996aa;
    font-size: 12px;
    margin-top: 5px;
}

.form-grid {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 18px;
}

.field label {
    display: block;
    color: #55516f;
    font-size: 13px;
    font-weight: 650;
    margin-bottom: 8px;
}

.field input,
.field select {
    width: 100%;
    padding: 12px 13px;
    border: 1px solid #e2e0ec;
    border-radius: 9px;
    background: #fbfbfe;
    color: #302d48;
    font-family: inherit;
    font-size: 14px;
    outline: none;
    transition: .2s;
}

.field input:focus,
.field select:focus {
    border-color: #7865d8;
    box-shadow: 0 0 0 3px rgba(120, 101, 216, .12);
    background: white;
}

.form-actions {
    display: flex;
    gap: 10px;
    margin-top: 22px;
}

.btn {
    border: none;
    border-radius: 8px;
    padding: 11px 18px;
    font-weight: 650;
    font-size: 13px;
    cursor: pointer;
    transition: .2s;
    font-family: inherit;
}

.btn-primary {
    background: #5c4bb2;
    color: white;
}

.btn-primary:hover {
    background: #45358f;
}

.btn-light {
    background: #efedf8;
    color: #51458d;
}

.btn-edit {
    background: #fff3d9;
    color: #a66a00;
    padding: 8px 12px;
}

.btn-delete {
    background: #ffe8eb;
    color: #c13d50;
    padding: 8px 12px;
}

.message {
    padding: 13px 16px;
    border-radius: 9px;
    margin-bottom: 20px;
    font-size: 14px;
}

.success {
    background: #e6f7ed;
    color: #187342;
}

.error {
    background: #ffebed;
    color: #b42f42;
}

.table-tools {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 18px;
}

.search-box {
    width: 270px;
    max-width: 100%;
    padding: 11px 13px;
    border: 1px solid #e3e1ed;
    border-radius: 9px;
    outline: none;
    font-family: inherit;
    font-size: 13px;
}

.search-box:focus {
    border-color: #7865d8;
}

.table-wrap {
    overflow-x: auto;
}

table {
    width: 100%;
    border-collapse: collapse;
    min-width: 900px;
}

th {
    background: #f6f4fc;
    color: #615b82;
    text-align: left;
    padding: 14px 13px;
    font-size: 12px;
    font-weight: 700;
    white-space: nowrap;
}

td {
    padding: 14px 13px;
    border-bottom: 1px solid #f0eff5;
    color: #55516a;
    font-size: 13px;
    vertical-align: middle;
}

tbody tr:hover {
    background: #fbfaff;
}

.student-name {
    color: #30294f;
    font-weight: 700;
}

.status-present {
    display: inline-block;
    background: #e5f7ed;
    color: #218653;
    padding: 6px 10px;
    border-radius: 20px;
    font-size: 11px;
    font-weight: 700;
}

.status-absent {
    display: inline-block;
    background: #ffebed;
    color: #c13d50;
    padding: 6px 10px;
    border-radius: 20px;
    font-size: 11px;
    font-weight: 700;
}

.action-cell {
    display: flex;
    align-items: center;
    gap: 7px;
}

.action-form {
    display: inline;
}

.empty {
    text-align: center;
    padding: 35px;
    color: #9996aa;
}

@media(max-width: 900px) {
    .sidebar {
        width: 190px;
    }

    .main {
        margin-left: 190px;
        width: calc(100% - 190px);
        padding: 25px 20px;
    }

    .stats {
        gap: 12px;
    }
}

@media(max-width: 650px) {
    .sidebar {
        display: none;
    }

    .main {
        margin-left: 0;
        width: 100%;
        padding: 20px 14px;
    }

    .stats,
    .form-grid {
        grid-template-columns: 1fr;
    }

    .topbar {
        align-items: flex-start;
    }

    .heading h1 {
        font-size: 23px;
    }

    .panel {
        padding: 18px;
    }

    .table-tools {
        align-items: stretch;
        flex-direction: column;
    }

    .search-box {
        width: 100%;
    }
}
</style>
</head>

<body>

<div class="layout">

    <aside class="sidebar">
        <div class="brand">Campus<span>+</span></div>
        <div class="sidebar-subtitle">College Management System</div>

        <div class="nav-label">MAIN MENU</div>
        <a href="dashboard.jsp" class="nav-link">Dashboard</a>
        <a href="departments" class="nav-link">Departments</a>
        <a href="students" class="nav-link">Students</a>
        <a href="faculty" class="nav-link">Faculty</a>
        <a href="courses" class="nav-link">Courses</a>

        <div class="nav-label">ACADEMICS</div>
        <a href="attendance" class="nav-link active">Attendance</a>
        <a href="exams" class="nav-link">Examinations</a>
        <a href="exam-results" class="nav-link">Results</a>

        <div class="nav-label">ACCOUNT</div>
        <a href="logout" class="nav-link">Logout</a>
    </aside>

    <main class="main">

        <div class="topbar">
            <div class="heading">
                <h1>Attendance Management</h1>
                <p>Track and manage student attendance records.</p>
            </div>
            <div class="admin-chip">Administrator</div>
        </div>

        <% if ("success".equals(status)) { %>
            <div class="message success">
                Attendance operation completed successfully.
            </div>
        <% } else if ("error".equals(status)) { %>
            <div class="message error">
                Operation failed. Check the selected records and duplicate attendance.
            </div>
        <% } %>

        <section class="stats">

            <div class="stat-card">
                <div class="stat-icon">TOTAL</div>
                <p>Total Records</p>
                <h2><%= totalRecords %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon green">PRESENT</div>
                <p>Present Records</p>
                <h2><%= presentCount %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon red">ABSENT</div>
                <p>Absent Records</p>
                <h2><%= absentCount %></h2>
            </div>

        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2 id="formTitle">Mark Student Attendance</h2>
                    <p>Select a student, course, date and attendance status.</p>
                </div>
            </div>

            <form action="attendance" method="post" id="attendanceForm">

                <input type="hidden" name="action" id="action" value="add">
                <input type="hidden" name="attendanceId" id="attendanceId">

                <div class="form-grid">

                    <div class="field">
                        <label>Select Student</label>
                        <select name="studentId" id="studentId" required>
                            <option value="">Select Student</option>

                            <% if (students != null) {
                                for (Student s : students) { %>

                                <option value="<%= s.getStudentId() %>">
                                    <%= esc(s.getFullName()) %> -
                                    <%= esc(s.getEnrollmentNumber()) %>
                                </option>

                            <%  }
                            } %>
                        </select>
                    </div>

                    <div class="field">
                        <label>Select Course</label>
                        <select name="courseId" id="courseId" required>
                            <option value="">Select Course</option>

                            <% if (courses != null) {
                                for (Course c : courses) { %>

                                <option value="<%= c.getCourseId() %>">
                                    <%= esc(c.getCourseName()) %>
                                    (<%= esc(c.getCourseCode()) %>)
                                </option>

                            <%  }
                            } %>
                        </select>
                    </div>

                    <div class="field">
                        <label>Attendance Date</label>
                        <input type="date" name="attendanceDate"
                               id="attendanceDate" required>
                    </div>

                    <div class="field">
                        <label>Attendance Status</label>
                        <select name="attendanceStatus"
                                id="attendanceStatus" required>
                            <option value="">Select Status</option>
                            <option value="PRESENT">Present</option>
                            <option value="ABSENT">Absent</option>
                        </select>
                    </div>

                    <div class="field">
                        <label>Remarks</label>
                        <input type="text" name="remarks" id="remarks"
                               placeholder="Optional remarks">
                    </div>

                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary"
                            id="submitButton">
                        Mark Attendance
                    </button>

                    <button type="button" class="btn btn-light"
                            onclick="resetForm()">
                        Clear
                    </button>
                </div>

            </form>

        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2>Attendance Records</h2>
                    <p>View, edit and delete recorded attendance.</p>
                </div>
            </div>

            <div class="table-tools">
                <input type="text" id="attendanceSearch"
                       class="search-box"
                       placeholder="Search student, course or status..."
                       onkeyup="searchAttendance()">

                <span style="font-size:12px;color:#9996aa;">
                    Total: <%= totalRecords %> records
                </span>
            </div>

            <div class="table-wrap">

                <table id="attendanceTable">

                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Student</th>
                            <th>Enrollment No.</th>
                            <th>Course</th>
                            <th>Date</th>
                            <th>Status</th>
                            <th>Remarks</th>
                            <th>Actions</th>
                        </tr>
                    </thead>

                    <tbody>

                    <% if (records != null && !records.isEmpty()) {
                        for (Attendance a : records) {
                            String attendanceState = a.getAttendanceStatus();
                    %>

                        <tr>
                            <td><%= a.getAttendanceId() %></td>

                            <td class="student-name">
                                <%= esc(a.getStudentName()) %>
                            </td>

                            <td><%= esc(a.getEnrollmentNumber()) %></td>

                            <td><%= esc(a.getCourseName()) %></td>

                            <td><%= a.getAttendanceDate() %></td>

                            <td>
                                <% if ("PRESENT".equalsIgnoreCase(attendanceState)) { %>
                                    <span class="status-present">PRESENT</span>
                                <% } else if ("ABSENT".equalsIgnoreCase(attendanceState)) { %>
                                    <span class="status-absent">ABSENT</span>
                                <% } else { %>
                                    <%= esc(attendanceState) %>
                                <% } %>
                            </td>

                            <td><%= esc(a.getRemarks()) %></td>

                            <td>
                                <div class="action-cell">

                                    <button type="button"
                                            class="btn btn-edit edit-attendance"
                                            data-id="<%= a.getAttendanceId() %>"
                                            data-student="<%= a.getStudentId() %>"
                                            data-course="<%= a.getCourseId() %>"
                                            data-date="<%= a.getAttendanceDate() %>"
                                            data-status="<%= esc(attendanceState) %>"
                                            data-remarks="<%= esc(a.getRemarks()) %>">
                                        Edit
                                    </button>

                                    <form action="attendance" method="post"
                                          class="action-form"
                                          onsubmit="return confirm('Delete this attendance record?');">

                                        <input type="hidden" name="action"
                                               value="delete">

                                        <input type="hidden" name="attendanceId"
                                               value="<%= a.getAttendanceId() %>">

                                        <button type="submit"
                                                class="btn btn-delete">
                                            Delete
                                        </button>

                                    </form>

                                </div>
                            </td>
                        </tr>

                    <%  }
                    } else { %>

                        <tr>
                            <td colspan="8" class="empty">
                                No attendance records found.
                            </td>
                        </tr>

                    <% } %>

                    </tbody>
                </table>

            </div>

        </section>

    </main>
</div>

<script>
document.querySelectorAll(".edit-attendance").forEach(function(button) {

    button.addEventListener("click", function() {

        document.getElementById("formTitle").innerText =
            "Update Attendance";

        document.getElementById("action").value = "update";
        document.getElementById("attendanceId").value = this.dataset.id;

        document.getElementById("studentId").value = this.dataset.student;
        document.getElementById("courseId").value = this.dataset.course;
        document.getElementById("attendanceDate").value = this.dataset.date;

        document.getElementById("attendanceStatus").value =
            this.dataset.status;

        document.getElementById("remarks").value =
            this.dataset.remarks;

        document.getElementById("submitButton").innerText =
            "Update Attendance";

        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });
    });
});

function resetForm() {

    document.getElementById("attendanceForm").reset();

    document.getElementById("action").value = "add";
    document.getElementById("attendanceId").value = "";

    document.getElementById("formTitle").innerText =
        "Mark Student Attendance";

    document.getElementById("submitButton").innerText =
        "Mark Attendance";
}

function searchAttendance() {

    var input = document.getElementById("attendanceSearch")
                     .value.toLowerCase();

    var rows = document.querySelectorAll("#attendanceTable tbody tr");

    rows.forEach(function(row) {

        row.style.display =
            row.innerText.toLowerCase().includes(input) ? "" : "none";

    });
}
</script>

</body>
</html>
