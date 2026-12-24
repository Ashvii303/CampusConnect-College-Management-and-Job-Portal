
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Student" %>
<%@ page import="com.college.model.Department" %>
<%@ page import="com.college.model.User" %>

<%
    User loggedUser = (User) session.getAttribute("user");

    if (loggedUser == null || !"ADMIN".equals(loggedUser.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Student> students =
        (List<Student>) request.getAttribute("students");

    List<Department> departments =
        (List<Department>) request.getAttribute("departments");

    String status = request.getParameter("status");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Student Management | Campus+</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

<style>
* {
    box-sizing: border-box;
}

body {
    margin: 0;
    background: #f5f4fc;
    font-family: Arial, sans-serif;
    color: #24213a;
}

.sidebar {
    width: 240px;
    min-height: 100vh;
    position: fixed;
    top: 0;
    left: 0;
    background: #211b42;
    color: white;
    padding: 28px 20px;
}

.brand {
    font-size: 25px;
    font-weight: bold;
    margin-bottom: 40px;
}

.sidebar a {
    display: block;
    color: #ded9f5;
    text-decoration: none;
    padding: 13px;
    border-radius: 10px;
    margin-bottom: 9px;
}

.sidebar a:hover,
.sidebar a.active {
    background: #7660d8;
    color: white;
}

.main {
    margin-left: 240px;
    padding: 35px;
}

.header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 15px;
    margin-bottom: 28px;
}

.header h2 {
    font-weight: bold;
}

.card-box {
    background: white;
    padding: 23px;
    border-radius: 17px;
    box-shadow: 0 4px 18px rgba(30,20,70,.05);
    margin-bottom: 25px;
}

.stat {
    font-size: 30px;
    font-weight: bold;
    color: #7058d6;
}

.stat-label {
    color: #77738b;
    font-size: 14px;
}

.form-control,
.form-select {
    padding: 11px;
    border-radius: 9px;
}

.btn-purple {
    background: #7058d6;
    color: white;
    border: none;
    padding: 11px 20px;
    border-radius: 9px;
}

.btn-purple:hover {
    background: #5942bd;
    color: white;
}

.table th {
    background: #f0edfb;
    color: #393253;
    white-space: nowrap;
}

.table td {
    vertical-align: middle;
}

.table-responsive {
    border-radius: 12px;
}

@media(max-width: 850px) {
    .sidebar {
        width: 100%;
        min-height: auto;
        position: relative;
    }

    .main {
        margin-left: 0;
        padding: 18px;
    }
}
</style>
</head>

<body>

<div class="sidebar">
    <div class="brand">Campus+</div>

    <a href="dashboard.jsp">Dashboard</a>
    <a href="departments">Departments</a>
    <a href="students" class="active">Students</a>
    <a href="faculty">Faculty</a>
    <a href="courses">Courses</a>
    <a href="attendance">Attendance</a>
    <a href="exams">Examinations</a>
    <a href="companies">Companies</a>
    <a href="jobs">Jobs</a>
    <a href="applications">Applications</a>
    <a href="logout">Logout</a>
</div>

<div class="main">

    <div class="header">
        <div>
            <h2>Student Management</h2>
            <p class="text-muted mb-0">
                Manage student records and academic information.
            </p>
        </div>

        <button class="btn-purple"
                onclick="document.getElementById('studentForm').scrollIntoView({behavior:'smooth'})">
            + Add Student
        </button>
    </div>

    <% if ("success".equals(status)) { %>
        <div class="alert alert-success">Student added successfully.</div>
    <% } else if ("updated".equals(status)) { %>
        <div class="alert alert-success">Student updated successfully.</div>
    <% } else if ("deleted".equals(status)) { %>
        <div class="alert alert-success">Student deleted successfully.</div>
    <% } else if ("invalidpassword".equals(status)) { %>
        <div class="alert alert-warning">Password must contain at least 8 characters.</div>
    <% } else if ("invalidcgpa".equals(status)) { %>
        <div class="alert alert-warning">Please enter a valid CGPA between 0 and 10.</div>
    <% } else if ("error".equals(status)) { %>
        <div class="alert alert-danger">Operation failed. Please check the entered information.</div>
    <% } %>

    <div class="row g-3 mb-4">

        <div class="col-md-4">
            <div class="card-box">
                <div class="stat">
                    <%= students == null ? 0 : students.size() %>
                </div>
                <div class="stat-label">Total Students</div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card-box">
                <div class="stat">
                    <%= departments == null ? 0 : departments.size() %>
                </div>
                <div class="stat-label">Total Departments</div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card-box">
                <div class="stat">Admin</div>
                <div class="stat-label">Management Access</div>
            </div>
        </div>

    </div>

    <div class="card-box" id="studentForm">

        <h4 class="mb-4" id="formTitle">Add New Student</h4>

        <form action="students" method="post" id="studentDataForm">

            <input type="hidden" name="action" id="action" value="add">
            <input type="hidden" name="studentId" id="studentId">
            <input type="hidden" name="userId" id="userId">

            <div class="row g-3">

                <div class="col-md-6">
                    <label class="form-label">Full Name</label>
                    <input type="text" class="form-control"
                           name="fullName" id="fullName" required>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Email Address</label>
                    <input type="email" class="form-control"
                           name="email" id="email" required>
                </div>

                <div class="col-md-6" id="passwordGroup">
                    <label class="form-label">Password</label>
                    <input type="password" class="form-control"
                           name="password" id="password" minlength="8">
                    <small class="text-muted">Minimum 8 characters.</small>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Enrollment Number</label>
                    <input type="text" class="form-control"
                           name="enrollmentNumber" id="enrollmentNumber" required>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Department</label>
                    <select class="form-select"
                            name="departmentId" id="departmentId" required>
                        <option value="">Select Department</option>
                        <% if (departments != null) {
                            for (Department d : departments) { %>
                                <option value="<%= d.getDepartmentId() %>">
                                    <%= d.getDepartmentName() %>
                                </option>
                        <%  }
                           } %>
                    </select>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Semester</label>
                    <select class="form-select"
                            name="semester" id="semester" required>
                        <option value="">Select Semester</option>
                        <% for (int i = 1; i <= 8; i++) { %>
                            <option value="<%= i %>">Semester <%= i %></option>
                        <% } %>
                    </select>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Admission Year</label>
                    <input type="number" class="form-control"
                           name="admissionYear" id="admissionYear" required>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Phone</label>
                    <input type="text" class="form-control"
                           name="phone" id="phone">
                </div>

                <div class="col-md-6">
                    <label class="form-label">Date of Birth</label>
                    <input type="date" class="form-control"
                           name="dateOfBirth" id="dateOfBirth">
                </div>

                <div class="col-md-6">
                    <label class="form-label">CGPA</label>
                    <input type="number" step="0.01" min="0" max="10"
                           class="form-control"
                           name="cgpa" id="cgpa" required>
                </div>

            </div>

            <div class="mt-4 d-flex gap-2">
                <button type="submit" class="btn-purple" id="submitButton">
                    Add Student
                </button>

                <button type="button" class="btn btn-secondary"
                        onclick="resetForm()">
                    Clear
                </button>
            </div>

        </form>
    </div>

    <div class="card-box">

        <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">
            <h4 class="mb-0">All Students</h4>

            <input type="text" id="searchInput"
                   class="form-control"
                   style="max-width:300px"
                   placeholder="Search students...">
        </div>

        <div class="table-responsive">

            <table class="table table-hover" id="studentTable">

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Name</th>
                        <th>Email</th>
                        <th>Enrollment No.</th>
                        <th>Department</th>
                        <th>Semester</th>
                        <th>CGPA</th>
                        <th>Actions</th>
                    </tr>
                </thead>

                <tbody>

                <% if (students != null && !students.isEmpty()) {
                    for (Student s : students) { %>

                    <tr>
                        <td><%= s.getStudentId() %></td>
                        <td><%= s.getFullName() %></td>
                        <td><%= s.getEmail() %></td>
                        <td><%= s.getEnrollmentNumber() %></td>
                        <td><%= s.getDepartmentName() %></td>
                        <td><%= s.getSemester() %></td>
                        <td><%= s.getCgpa() %></td>

                        <td>
                            <button type="button"
                                    class="btn btn-sm btn-outline-primary mb-1"
                                    onclick="editStudent(this)"
                                    data-id="<%= s.getStudentId() %>"
                                    data-userid="<%= s.getUserId() %>"
                                    data-name="<%= s.getFullName() %>"
                                    data-email="<%= s.getEmail() %>"
                                    data-enrollment="<%= s.getEnrollmentNumber() %>"
                                    data-department="<%= s.getDepartmentId() %>"
                                    data-semester="<%= s.getSemester() %>"
                                    data-year="<%= s.getAdmissionYear() %>"
                                    data-phone="<%= s.getPhone() %>"
                                    data-dob="<%= s.getDateOfBirth() %>"
                                    data-cgpa="<%= s.getCgpa() %>">
                                Edit
                            </button>

                            <form action="students" method="post"
                                  style="display:inline"
                                  onsubmit="return confirm('Delete this student?');">

                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="studentId"
                                       value="<%= s.getStudentId() %>">

                                <button type="submit"
                                        class="btn btn-sm btn-outline-danger mb-1">
                                    Delete
                                </button>
                            </form>
                        </td>
                    </tr>

                <%  }
                   } else { %>

                    <tr>
                        <td colspan="8" class="text-center text-muted py-4">
                            No student records found.
                        </td>
                    </tr>

                <% } %>

                </tbody>
            </table>

        </div>
    </div>

</div>

<script>
function editStudent(button) {

    document.getElementById("formTitle").innerText = "Update Student";
    document.getElementById("action").value = "update";
    document.getElementById("studentId").value = button.dataset.id;
    document.getElementById("userId").value = button.dataset.userid;

    document.getElementById("fullName").value = button.dataset.name;
    document.getElementById("email").value = button.dataset.email;
    document.getElementById("enrollmentNumber").value = button.dataset.enrollment;
    document.getElementById("departmentId").value = button.dataset.department;
    document.getElementById("semester").value = button.dataset.semester;
    document.getElementById("admissionYear").value = button.dataset.year;
    document.getElementById("phone").value = button.dataset.phone;
    document.getElementById("dateOfBirth").value = button.dataset.dob;
    document.getElementById("cgpa").value = button.dataset.cgpa;

    document.getElementById("passwordGroup").style.display = "none";
    document.getElementById("password").required = false;

    document.getElementById("submitButton").innerText = "Update Student";

    document.getElementById("studentForm").scrollIntoView({
        behavior: "smooth"
    });
}

function resetForm() {

    document.getElementById("studentDataForm").reset();

    document.getElementById("action").value = "add";
    document.getElementById("studentId").value = "";
    document.getElementById("userId").value = "";

    document.getElementById("formTitle").innerText = "Add New Student";
    document.getElementById("submitButton").innerText = "Add Student";

    document.getElementById("passwordGroup").style.display = "block";
    document.getElementById("password").required = false;
}

document.getElementById("searchInput").addEventListener("keyup", function() {

    let searchValue = this.value.toLowerCase();
    let rows = document.querySelectorAll("#studentTable tbody tr");

    rows.forEach(function(row) {
        row.style.display = row.innerText.toLowerCase().includes(searchValue)
            ? ""
            : "none";
    });

});
</script>

</body>
</html>
