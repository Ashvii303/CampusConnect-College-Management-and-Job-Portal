
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Department" %>

<%
    if (session.getAttribute("user") == null ||
        !"ADMIN".equals(session.getAttribute("userRole"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Department> departments =
        (List<Department>) request.getAttribute("departments");

    String status = request.getParameter("status");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Department Management</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            background: #f3f5f9;
            color: #263247;
        }

        .header {
            background: #172b4d;
            color: white;
            padding: 22px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .header h2 {
            font-size: 23px;
        }

        .header a {
            color: white;
            text-decoration: none;
            background: #e74c3c;
            padding: 10px 18px;
            border-radius: 6px;
        }

        .container {
            width: 90%;
            max-width: 1100px;
            margin: 35px auto;
        }

        .back {
            display: inline-block;
            margin-bottom: 20px;
            color: #2563eb;
            text-decoration: none;
        }

        .card {
            background: white;
            padding: 28px;
            border-radius: 12px;
            margin-bottom: 28px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.06);
        }

        .card h3 {
            margin-bottom: 22px;
            color: #172b4d;
        }

        .form-group {
            margin-bottom: 18px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
        }

        input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ccd3df;
            border-radius: 6px;
            font-size: 15px;
        }

        button {
            border: none;
            padding: 11px 18px;
            border-radius: 6px;
            cursor: pointer;
            color: white;
            font-size: 14px;
        }

        .add-btn {
            background: #2563eb;
        }

        .update-btn {
            background: #16a34a;
        }

        .edit-btn {
            background: #f59e0b;
            margin-right: 5px;
        }

        .delete-btn {
            background: #dc2626;
        }

        .table-wrapper {
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 15px;
            text-align: left;
            border-bottom: 1px solid #e5e7eb;
        }

        th {
            background: #edf2f8;
        }

        .message {
            padding: 13px;
            margin-bottom: 20px;
            border-radius: 6px;
        }

        .success {
            background: #dcfce7;
            color: #166534;
        }

        .error {
            background: #fee2e2;
            color: #991b1b;
        }

        .empty {
            text-align: center;
            padding: 25px;
            color: #777;
        }

        @media(max-width: 600px) {
            .header {
                padding: 18px;
            }

            .container {
                width: 95%;
            }
        }
    </style>
</head>

<body>

<div class="header">
    <h2>College Management System</h2>
    <a href="logout">Logout</a>
</div>

<div class="container">

    <a href="dashboard.jsp" class="back">
        ← Back to Dashboard
    </a>

    <h2 style="margin-bottom: 25px;">
        Department Management
    </h2>

    <% if ("success".equals(status)) { %>
        <div class="message success">
            Operation completed successfully!
        </div>
    <% } else if ("error".equals(status)) { %>
        <div class="message error">
            Operation failed. Check the department details and try again.
        </div>
    <% } %>

    <!-- Add Department Form -->

    <div class="card">

        <h3 id="formTitle">Add New Department</h3>

        <form action="departments" method="post" id="departmentForm">

            <input type="hidden" name="action" value="add" id="action">

            <input type="hidden" name="departmentId" id="departmentId">

            <div class="form-group">
                <label>Department Name</label>
                <input type="text"
                       name="departmentName"
                       id="departmentName"
                       placeholder="Enter department name"
                       maxlength="100"
                       required>
            </div>

            <div class="form-group">
                <label>Department Code</label>
                <input type="text"
                       name="departmentCode"
                       id="departmentCode"
                       placeholder="Example: COMP"
                       maxlength="20"
                       required>
            </div>

            <button type="submit" class="add-btn" id="submitBtn">
                Add Department
            </button>

            <button type="button"
                    onclick="resetForm()"
                    style="background:#64748b;">
                Clear
            </button>

        </form>

    </div>

    <!-- Department List -->

    <div class="card">

        <h3>All Departments</h3>

        <div class="table-wrapper">

            <table>

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Department Name</th>
                        <th>Department Code</th>
                        <th>Actions</th>
                    </tr>
                </thead>

                <tbody>

                <% if (departments != null && !departments.isEmpty()) {
                    for (Department d : departments) { %>

                    <tr>

                        <td><%= d.getDepartmentId() %></td>

                        <td><%= d.getDepartmentName() %></td>

                        <td><%= d.getDepartmentCode() %></td>

                        <td>

                            <button type="button"
                                    class="edit-btn"
                                    onclick="editDepartment(
                                        '<%= d.getDepartmentId() %>',
                                        '<%= d.getDepartmentName().replace("\\", "\\\\").replace("'", "\\'") %>',
                                        '<%= d.getDepartmentCode().replace("\\", "\\\\").replace("'", "\\'") %>'
                                    )">
                                Edit
                            </button>

                            <form action="departments"
                                  method="post"
                                  style="display:inline;"
                                  onsubmit="return confirm('Are you sure you want to delete this department?');">

                                <input type="hidden"
                                       name="action"
                                       value="delete">

                                <input type="hidden"
                                       name="departmentId"
                                       value="<%= d.getDepartmentId() %>">

                                <button type="submit" class="delete-btn">
                                    Delete
                                </button>

                            </form>

                        </td>

                    </tr>

                <% } } else { %>

                    <tr>
                        <td colspan="4" class="empty">
                            No departments available. Add your first department.
                        </td>
                    </tr>

                <% } %>

                </tbody>

            </table>

        </div>

    </div>

</div>

<script>

function editDepartment(id, name, code) {

    document.getElementById("departmentId").value = id;
    document.getElementById("departmentName").value = name;
    document.getElementById("departmentCode").value = code;

    document.getElementById("action").value = "update";

    document.getElementById("formTitle").innerText =
        "Update Department";

    document.getElementById("submitBtn").innerText =
        "Update Department";

    document.getElementById("submitBtn").className =
        "update-btn";

    window.scrollTo({
        top: 0,
        behavior: "smooth"
    });
}

function resetForm() {

    document.getElementById("departmentForm").reset();

    document.getElementById("departmentId").value = "";
    document.getElementById("action").value = "add";

    document.getElementById("formTitle").innerText =
        "Add New Department";

    document.getElementById("submitBtn").innerText =
        "Add Department";

    document.getElementById("submitBtn").className =
        "add-btn";
}

</script>

</body>
</html>
