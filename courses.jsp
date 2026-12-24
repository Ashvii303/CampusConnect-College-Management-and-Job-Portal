
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Course" %>
<%@ page import="com.college.model.Department" %>
<%@ page import="com.college.model.User" %>

<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("\"", "&quot;")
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

    List<Course> courses =
        (List<Course>) request.getAttribute("courses");

    List<Department> departments =
        (List<Department>) request.getAttribute("departments");

    String status = request.getParameter("status");

    int totalCourses = courses == null ? 0 : courses.size();
    int totalDepartments = departments == null ? 0 : departments.size();
    int totalCredits = 0;

    if (courses != null) {
        for (Course c : courses) {
            totalCredits += c.getCredits();
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Course Management | Campus+</title>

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
    letter-spacing: .5px;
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
    width: 42px;
    height: 42px;
    display: grid;
    place-items: center;
    border-radius: 12px;
    background: #eeeaff;
    font-size: 21px;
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
.field select,
.field textarea {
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
.field select:focus,
.field textarea:focus {
    border-color: #7865d8;
    box-shadow: 0 0 0 3px rgba(120, 101, 216, .12);
    background: white;
}

.field textarea {
    resize: vertical;
    min-height: 45px;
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

.btn-light:hover {
    background: #e2def5;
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
    width: 260px;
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
    min-width: 850px;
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

.course-name {
    color: #30294f;
    font-weight: 700;
}

.code-tag {
    display: inline-block;
    background: #eeeaff;
    color: #5c4bb2;
    padding: 5px 9px;
    border-radius: 6px;
    font-size: 11px;
    font-weight: 700;
}

.semester-tag {
    background: #e9f4ff;
    color: #3475ae;
    padding: 5px 9px;
    border-radius: 6px;
    font-size: 11px;
    white-space: nowrap;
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

    .stats {
        grid-template-columns: 1fr;
    }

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
        <a href="dashboard.jsp" class="nav-link">▦ Dashboard</a>
        <a href="departments" class="nav-link">▤ Departments</a>
        <a href="students" class="nav-link">♙ Students</a>
        <a href="faculty" class="nav-link">♟ Faculty</a>
        <a href="courses" class="nav-link active">▣ Courses</a>

        <div class="nav-label">ACADEMICS</div>
        <a href="attendance" class="nav-link">◷ Attendance</a>
        <a href="exams" class="nav-link">▤ Examinations</a>
        <a href="exam-results" class="nav-link">▧ Results</a>

        <div class="nav-label">ACCOUNT</div>
        <a href="logout" class="nav-link">↪ Logout</a>
    </aside>

    <main class="main">

        <div class="topbar">
            <div class="heading">
                <h1>Course Management</h1>
                <p>Create, update and manage academic courses.</p>
            </div>
            <div class="admin-chip">Administrator</div>
        </div>

        <% if ("success".equals(status)) { %>
            <div class="message success">✓ Course operation completed successfully.</div>
        <% } else if ("error".equals(status)) { %>
            <div class="message error">⚠ Operation failed. Check duplicate course codes or invalid data.</div>
        <% } %>

        <section class="stats">
            <div class="stat-card">
                <div class="stat-icon">▣</div>
                <p>Total Courses</p>
                <h2><%= totalCourses %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon">▤</div>
                <p>Departments</p>
                <h2><%= totalDepartments %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon">★</div>
                <p>Total Course Credits</p>
                <h2><%= totalCredits %></h2>
            </div>
        </section>

        <section class="panel">
            <div class="panel-header">
                <div>
                    <h2 id="formTitle">＋ Add New Course</h2>
                    <p>Enter the course details below.</p>
                </div>
            </div>

            <form action="courses" method="post" id="courseForm">

                <input type="hidden" name="action" id="action" value="add">
                <input type="hidden" name="courseId" id="courseId">

                <div class="form-grid">

                    <div class="field">
                        <label>Course Name</label>
                        <input type="text" name="courseName" id="courseName"
                               placeholder="Enter course name" required>
                    </div>

                    <div class="field">
                        <label>Course Code</label>
                        <input type="text" name="courseCode" id="courseCode"
                               placeholder="Example: CS301" required>
                    </div>

                    <div class="field">
                        <label>Department</label>
                        <select name="departmentId" id="departmentId" required>
                            <option value="">Select Department</option>
                            <% if (departments != null) {
                                for (Department d : departments) { %>
                                    <option value="<%= d.getDepartmentId() %>">
                                        <%= esc(d.getDepartmentName()) %>
                                    </option>
                            <%  }
                            } %>
                        </select>
                    </div>

                    <div class="field">
                        <label>Semester</label>
                        <select name="semester" id="semester" required>
                            <option value="">Select Semester</option>
                            <% for (int i = 1; i <= 8; i++) { %>
                                <option value="<%= i %>">Semester <%= i %></option>
                            <% } %>
                        </select>
                    </div>

                    <div class="field">
                        <label>Credits</label>
                        <input type="number" name="credits" id="credits"
                               min="1" max="20" placeholder="Enter credits" required>
                    </div>

                    <div class="field">
                        <label>Description</label>
                        <textarea name="description" id="description"
                                  rows="2" placeholder="Enter course description"></textarea>
                    </div>

                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary" id="submitButton">
                        Add Course
                    </button>
                    <button type="button" class="btn btn-light" onclick="resetForm()">
                        Clear
                    </button>
                </div>

            </form>
        </section>

        <section class="panel">

            <div class="panel-header">
                <div>
                    <h2>All Courses</h2>
                    <p>View and manage all available courses.</p>
                </div>
            </div>

            <div class="table-tools">
                <input type="text" id="courseSearch" class="search-box"
                       placeholder="Search courses..." onkeyup="searchCourses()">
                <span style="font-size:12px;color:#9996aa;">
                    Total: <%= totalCourses %> courses
                </span>
            </div>

            <div class="table-wrap">
                <table id="courseTable">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Course Name</th>
                            <th>Code</th>
                            <th>Department</th>
                            <th>Semester</th>
                            <th>Credits</th>
                            <th>Description</th>
                            <th>Actions</th>
                        </tr>
                    </thead>

                    <tbody>
                    <% if (courses != null && !courses.isEmpty()) {
                        for (Course c : courses) { %>

                        <tr>
                            <td><%= c.getCourseId() %></td>

                            <td class="course-name">
                                <%= esc(c.getCourseName()) %>
                            </td>

                            <td>
                                <span class="code-tag">
                                    <%= esc(c.getCourseCode()) %>
                                </span>
                            </td>

                            <td><%= esc(c.getDepartmentName()) %></td>

                            <td>
                                <span class="semester-tag">
                                    Semester <%= c.getSemester() %>
                                </span>
                            </td>

                            <td><%= c.getCredits() %></td>

                            <td><%= esc(c.getDescription()) %></td>

                            <td>
                                <div class="action-cell">

                                    <button type="button"
                                            class="btn btn-edit edit-course"
                                            data-id="<%= c.getCourseId() %>"
                                            data-name="<%= esc(c.getCourseName()) %>"
                                            data-code="<%= esc(c.getCourseCode()) %>"
                                            data-department="<%= c.getDepartmentId() %>"
                                            data-semester="<%= c.getSemester() %>"
                                            data-credits="<%= c.getCredits() %>"
                                            data-description="<%= esc(c.getDescription()) %>">
                                        Edit
                                    </button>

                                    <form action="courses" method="post"
                                          class="action-form"
                                          onsubmit="return confirm('Are you sure you want to delete this course?');">

                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="courseId"
                                               value="<%= c.getCourseId() %>">

                                        <button type="submit" class="btn btn-delete">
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
                                No courses found. Add your first course above.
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
document.querySelectorAll(".edit-course").forEach(function(button) {
    button.addEventListener("click", function() {

        document.getElementById("formTitle").innerText = "✎ Update Course";
        document.getElementById("action").value = "update";

        document.getElementById("courseId").value = this.dataset.id;
        document.getElementById("courseName").value = this.dataset.name;
        document.getElementById("courseCode").value = this.dataset.code;
        document.getElementById("departmentId").value = this.dataset.department;
        document.getElementById("semester").value = this.dataset.semester;
        document.getElementById("credits").value = this.dataset.credits;
        document.getElementById("description").value = this.dataset.description;

        document.getElementById("submitButton").innerText = "Update Course";

        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });
    });
});

function resetForm() {
    document.getElementById("courseForm").reset();

    document.getElementById("action").value = "add";
    document.getElementById("courseId").value = "";

    document.getElementById("formTitle").innerText = "＋ Add New Course";
    document.getElementById("submitButton").innerText = "Add Course";
}

function searchCourses() {
    var input = document.getElementById("courseSearch").value.toLowerCase();
    var rows = document.querySelectorAll("#courseTable tbody tr");

    rows.forEach(function(row) {
        row.style.display =
            row.innerText.toLowerCase().includes(input) ? "" : "none";
    });
}
</script>

</body>
</html>
