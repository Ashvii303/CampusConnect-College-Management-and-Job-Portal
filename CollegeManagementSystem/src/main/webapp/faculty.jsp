
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Faculty" %>
<%@ page import="com.college.model.Department" %>
<%@ page import="com.college.model.User" %>

<%
    User loggedUser = (User) session.getAttribute("user");

    if (loggedUser == null || !"ADMIN".equals(loggedUser.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Faculty> facultyList =
        (List<Faculty>) request.getAttribute("facultyList");

    List<Department> departments =
        (List<Department>) request.getAttribute("departments");

    String status = request.getParameter("status");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Faculty Management | Campus+</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

<style>
* { box-sizing: border-box; }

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

.header h2 { font-weight: bold; }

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

.form-control, .form-select {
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

.table td { vertical-align: middle; }

@media(max-width:850px) {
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
    <a href="students">Students</a>
    <a href="faculty" class="active">Faculty</a>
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
            <h2>Faculty Management</h2>
            <p class="text-muted mb-0">
                Manage faculty members and their department details.
            </p>
        </div>

        <button class="btn-purple"
                onclick="document.getElementById('facultyForm').scrollIntoView({behavior:'smooth'})">
            + Add Faculty
        </button>
    </div>

    <% if ("success".equals(status)) { %>
        <div class="alert alert-success">Faculty added successfully.</div>
    <% } else if ("updated".equals(status)) { %>
        <div class="alert alert-success">Faculty updated successfully.</div>
    <% } else if ("deleted".equals(status)) { %>
        <div class="alert alert-success">Faculty deleted successfully.</div>
    <% } else if ("invalidpassword".equals(status)) { %>
        <div class="alert alert-warning">Password must contain at least 8 characters.</div>
    <% } else if ("error".equals(status)) { %>
        <div class="alert alert-danger">Operation failed. Please check the details.</div>
    <% } %>

    <div class="row g-3 mb-4">
        <div class="col-md-6">
            <div class="card-box">
                <div class="stat">
                    <%= facultyList == null ? 0 : facultyList.size() %>
                </div>
                <div class="stat-label">Total Faculty Members</div>
            </div>
        </div>

        <div class="col-md-6">
            <div class="card-box">
                <div class="stat">
                    <%= departments == null ? 0 : departments.size() %>
                </div>
                <div class="stat-label">Departments</div>
            </div>
        </div>
    </div>

    <div class="card-box" id="facultyForm">

        <h4 class="mb-4" id="formTitle">Add New Faculty</h4>

        <form action="faculty" method="post" id="facultyDataForm">

            <input type="hidden" name="action" id="action" value="add">
            <input type="hidden" name="facultyId" id="facultyId">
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
                    <label class="form-label">Employee ID</label>
                    <input type="text" class="form-control"
                           name="employeeId" id="employeeId" required>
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
                    <label class="form-label">Phone</label>
                    <input type="text" class="form-control"
                           name="phone" id="phone">
                </div>

                <div class="col-md-6">
                    <label class="form-label">Designation</label>
                    <input type="text" class="form-control"
                           name="designation" id="designation" required>
                </div>

            </div>

            <div class="mt-4 d-flex gap-2">
                <button type="submit" class="btn-purple" id="submitButton">
                    Add Faculty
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
            <h4 class="mb-0">All Faculty Members</h4>

            <input type="text" id="searchInput"
                   class="form-control"
                   style="max-width:300px"
                   placeholder="Search faculty...">
        </div>

        <div class="table-responsive">
            <table class="table table-hover" id="facultyTable">

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Name</th>
                        <th>Email</th>
                        <th>Employee ID</th>
                        <th>Department</th>
                        <th>Designation</th>
                        <th>Phone</th>
                        <th>Actions</th>
                    </tr>
                </thead>

                <tbody>

                <% if (facultyList != null && !facultyList.isEmpty()) {
                    for (Faculty f : facultyList) { %>

                    <tr>
                        <td><%= f.getFacultyId() %></td>
                        <td><%= f.getFullName() %></td>
                        <td><%= f.getEmail() %></td>
                        <td><%= f.getEmployeeId() %></td>
                        <td><%= f.getDepartmentName() %></td>
                        <td><%= f.getDesignation() %></td>
                        <td><%= f.getPhone() %></td>

                        <td>
                            <button type="button"
                                    class="btn btn-sm btn-outline-primary mb-1"
                                    onclick="editFaculty(this)"
                                    data-id="<%= f.getFacultyId() %>"
                                    data-userid="<%= f.getUserId() %>"
                                    data-name="<%= f.getFullName() %>"
                                    data-email="<%= f.getEmail() %>"
                                    data-employee="<%= f.getEmployeeId() %>"
                                    data-department="<%= f.getDepartmentId() %>"
                                    data-phone="<%= f.getPhone() %>"
                                    data-designation="<%= f.getDesignation() %>">
                                Edit
                            </button>

                            <form action="faculty" method="post"
                                  style="display:inline"
                                  onsubmit="return confirm('Delete this faculty member?');">

                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="facultyId"
                                       value="<%= f.getFacultyId() %>">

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
                            No faculty records found.
                        </td>
                    </tr>

                <% } %>

                </tbody>
            </table>
        </div>
    </div>

</div>

<script>
function editFaculty(button) {

    document.getElementById("formTitle").innerText = "Update Faculty";
    document.getElementById("action").value = "update";

    document.getElementById("facultyId").value = button.dataset.id;
    document.getElementById("userId").value = button.dataset.userid;

    document.getElementById("fullName").value = button.dataset.name;
    document.getElementById("email").value = button.dataset.email;
    document.getElementById("employeeId").value = button.dataset.employee;
    document.getElementById("departmentId").value = button.dataset.department;
    document.getElementById("phone").value = button.dataset.phone;
    document.getElementById("designation").value = button.dataset.designation;

    document.getElementById("passwordGroup").style.display = "none";
    document.getElementById("password").required = false;

    document.getElementById("submitButton").innerText = "Update Faculty";

    document.getElementById("facultyForm").scrollIntoView({
        behavior: "smooth"
    });
}

function resetForm() {

    document.getElementById("facultyDataForm").reset();

    document.getElementById("action").value = "add";
    document.getElementById("facultyId").value = "";
    document.getElementById("userId").value = "";

    document.getElementById("formTitle").innerText = "Add New Faculty";
    document.getElementById("submitButton").innerText = "Add Faculty";

    document.getElementById("passwordGroup").style.display = "block";
    document.getElementById("password").required = false;
}

document.getElementById("searchInput").addEventListener("keyup", function() {

    let value = this.value.toLowerCase();

    document.querySelectorAll("#facultyTable tbody tr").forEach(function(row) {
        row.style.display =
            row.innerText.toLowerCase().includes(value) ? "" : "none";
    });
});
</script>

</body>
</html>
