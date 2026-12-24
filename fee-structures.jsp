
<%@ page import="com.college.model.Department" %>
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.FeeStructure" %>
<%@ page import="com.college.model.User" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.nio.charset.StandardCharsets" %>

<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%
    User loggedUser = (User) session.getAttribute("user");

    if (loggedUser == null || !"ADMIN".equals(loggedUser.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<FeeStructure> feeStructures =
        (List<FeeStructure>) request.getAttribute("feeStructures");

    List<Department> departments =
        (List<Department>) request.getAttribute("departments");

    int totalStructures = feeStructures == null ? 0 : feeStructures.size();
    double totalAmount = 0;

    if (feeStructures != null) {
        for (FeeStructure fee : feeStructures) {
            totalAmount += fee.getTotalFee();
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Fee Structures | Campus+</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Arial, sans-serif;
    background: #f5f6fc;
    color: #252642;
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
    flex-shrink: 0;
}

.logo {
    font-size: 25px;
    font-weight: 800;
    margin: 5px 12px 40px;
}

.logo span {
    color: #a99aff;
}

.menu-title {
    color: #a9a3c8;
    font-size: 11px;
    letter-spacing: 1.5px;
    margin: 25px 12px 12px;
}

.nav-link {
    display: block;
    padding: 13px 14px;
    margin: 6px 0;
    color: #dedbef;
    text-decoration: none;
    border-radius: 9px;
    font-size: 14px;
    transition: .2s;
}

.nav-link:hover,
.nav-link.active {
    background: #5545a0;
    color: white;
}

.main {
    flex: 1;
    min-width: 0;
    padding: 30px 35px;
}

.topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 30px;
}

.topbar h1 {
    font-size: 26px;
    color: #27234d;
}

.topbar p {
    color: #85849a;
    font-size: 13px;
    margin-top: 5px;
}

.admin {
    background: white;
    padding: 10px 17px;
    border-radius: 10px;
    color: #5545a0;
    font-size: 13px;
    font-weight: 600;
}

.stats {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 18px;
    margin-bottom: 25px;
}

.stat-card {
    background: white;
    padding: 23px;
    border-radius: 14px;
    box-shadow: 0 4px 15px #25234a0a;
    border: 1px solid #eeedf5;
}

.stat-card p {
    color: #85849a;
    font-size: 13px;
    margin-bottom: 12px;
}

.stat-card h2 {
    font-size: 27px;
    color: #30265e;
}

.content-grid {
    display: grid;
    grid-template-columns: 350px minmax(0, 1fr);
    gap: 22px;
    align-items: start;
}

.panel {
    background: white;
    border-radius: 14px;
    padding: 24px;
    box-shadow: 0 4px 15px #25234a0a;
    border: 1px solid #eeedf5;
}

.panel h3 {
    font-size: 18px;
    margin-bottom: 6px;
    color: #30265e;
}

.subtitle {
    font-size: 12px;
    color: #9290a3;
    margin-bottom: 22px;
}

label {
    display: block;
    font-size: 12px;
    font-weight: 600;
    color: #55536e;
    margin: 15px 0 7px;
}

input, select, textarea {
    width: 100%;
    padding: 11px 12px;
    border: 1px solid #e3e1ed;
    border-radius: 8px;
    font-family: inherit;
    font-size: 13px;
    outline: none;
    background: #fff;
    color: #33314d;
}

input:focus, select:focus, textarea:focus {
    border-color: #7664ce;
    box-shadow: 0 0 0 3px #7664ce18;
}

textarea {
    resize: vertical;
}

.btn {
    border: none;
    padding: 11px 15px;
    border-radius: 8px;
    cursor: pointer;
    font-weight: 600;
    font-size: 12px;
    transition: .2s;
}

.btn-primary {
    background: #5948a8;
    color: white;
}

.btn-primary:hover {
    background: #44348d;
}

.btn-light {
    background: #efedf8;
    color: #51438e;
}

.btn-edit {
    background: #e9f7f0;
    color: #188454;
}

.btn-delete {
    background: #fff0f0;
    color: #d34444;
}

.form-actions {
    display: flex;
    gap: 9px;
    margin-top: 20px;
}

.form-actions button {
    flex: 1;
}

.table-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 12px;
    flex-wrap: wrap;
    margin-bottom: 18px;
}

.search {
    max-width: 230px;
}

.table-wrap {
    overflow-x: auto;
}

table {
    width: 100%;
    border-collapse: collapse;
    min-width: 700px;
}

th {
    text-align: left;
    padding: 13px 12px;
    background: #f6f4fc;
    color: #625b83;
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: .4px;
}

td {
    padding: 14px 12px;
    border-bottom: 1px solid #f0eff5;
    font-size: 12px;
    color: #55536c;
}

tr:hover td {
    background: #fcfbff;
}

.semester-tag {
    background: #f0edff;
    color: #604eb0;
    padding: 5px 9px;
    border-radius: 20px;
    font-weight: 600;
}

.amount {
    font-weight: 700;
    color: #30265e;
}

.actions {
    display: flex;
    gap: 7px;
    align-items: center;
}

.actions form {
    margin: 0;
}

.empty {
    text-align: center;
    padding: 30px;
    color: #9693a8;
}

@media(max-width: 1050px) {
    .content-grid {
        grid-template-columns: 1fr;
    }
}

@media(max-width: 700px) {
    .layout {
        display: block;
    }

    .sidebar {
        width: 100%;
        padding: 15px;
    }

    .logo {
        margin: 5px 10px 15px;
    }

    .menu-title {
        display: none;
    }

    .nav-link {
        display: inline-block;
        padding: 9px;
        font-size: 12px;
    }

    .main {
        padding: 20px 14px;
    }

    .topbar {
        align-items: flex-start;
        flex-direction: column;
    }

    .stats {
        grid-template-columns: 1fr;
    }

    .panel {
        padding: 17px;
    }
}
</style>
</head>

<body>

<div class="layout">

    <aside class="sidebar">
        <div class="logo">Campus<span>+</span></div>

        <div class="menu-title">MAIN MENU</div>
        <a href="dashboard.jsp" class="nav-link">⌂ Dashboard</a>
        <a href="students" class="nav-link">♙ Students</a>
        <a href="faculty" class="nav-link">♧ Faculty</a>
        <a href="departments" class="nav-link">▦ Departments</a>
        <a href="courses" class="nav-link">▤ Courses</a>

        <div class="menu-title">FINANCE</div>
        <a href="fee-structures" class="nav-link active">₹ Fee Structures</a>
        <a href="student-fees" class="nav-link">▣ Student Fees</a>
        <a href="fee-payments" class="nav-link">▤ Fee Payments</a>

        <div class="menu-title">ACCOUNT</div>
        <a href="LogoutServlet" class="nav-link">↪ Logout</a>
    </aside>

    <main class="main">

        <div class="topbar">
            <div>
                <h1>Fee Structure Management</h1>
                <p>Manage department-wise academic fees and semester charges.</p>
            </div>
            <div class="admin">Administrator</div>
        </div>

        <div class="stats">
            <div class="stat-card">
                <p>Total Fee Structures</p>
                <h2><%= totalStructures %></h2>
            </div>

            <div class="stat-card">
                <p>Combined Fee Amount</p>
                <h2>₹ <%= String.format("%,.2f", totalAmount) %></h2>
            </div>
        </div>

        <div class="content-grid">

            <section class="panel">
                <h3 id="formTitle">Add Fee Structure</h3>
                <p class="subtitle">Enter the academic fee details below.</p>

                <form action="fee-structures" method="post">
                    <input type="hidden" name="action" id="action" value="add">
                    <input type="hidden" name="feeStructureId" id="feeStructureId">

                    <label>Department</label>
                    <select name="departmentId" id="departmentId" required>
                        <option value="">Select Department</option>
                        <% if (departments != null) {
                            for (Department dept : departments) { %>
                                <option value="<%= dept.getDepartmentId() %>">
                                    <%= dept.getDepartmentName() %>
                                </option>
                        <%  }
                           } %>
                    </select>

                    <label>Semester</label>
                    <select name="semester" id="semester" required>
                        <option value="">Select Semester</option>
                        <% for (int i = 1; i <= 8; i++) { %>
                            <option value="<%= i %>">Semester <%= i %></option>
                        <% } %>
                    </select>

                    <label>Academic Year</label>
                    <input type="text" name="academicYear" id="academicYear"
                        placeholder="2026-2027" required>

                    <label>Total Fee (₹)</label>
                    <input type="number" name="totalFee" id="totalFee"
                        min="0.01" step="0.01" placeholder="Enter total fee" required>

                    <label>Description</label>
                    <textarea name="description" id="description"
                        rows="3" placeholder="Enter fee details..."></textarea>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary" id="saveBtn">
                            Save Fee Structure
                        </button>
                        <button type="button" class="btn btn-light"
                            onclick="resetForm()">Clear</button>
                    </div>
                </form>
            </section>

            <section class="panel">
                <div class="table-heading">
                    <div>
                        <h3>All Fee Structures</h3>
                        <p class="subtitle">View and manage configured fees.</p>
                    </div>

                    <input type="text" class="search" id="searchInput"
                        placeholder="Search fee structures...">
                </div>

                <div class="table-wrap">
                    <table id="feeTable">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Department</th>
                                <th>Semester</th>
                                <th>Academic Year</th>
                                <th>Total Fee</th>
                                <th>Description</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                        <% if (feeStructures != null && !feeStructures.isEmpty()) {
                            for (FeeStructure fee : feeStructures) {
                                String description = fee.getDescription() == null
                                    ? "" : fee.getDescription();

                                String encodedDescription = Base64.getEncoder()
                                    .encodeToString(description.getBytes(StandardCharsets.UTF_8));
                        %>
                            <tr>
                                <td><%= fee.getFeeStructureId() %></td>
                                <td><%= fee.getDepartmentName() %></td>
                                <td><span class="semester-tag">
                                    <%= fee.getSemester() %>
                                </span></td>
                                <td><%= fee.getAcademicYear() %></td>
                                <td class="amount">
                                    ₹ <%= String.format("%,.2f", fee.getTotalFee()) %>
                                </td>
                                <td><%= description %></td>
                                <td>
                                    <div class="actions">
                                        <button type="button" class="btn btn-edit"
                                            data-id="<%= fee.getFeeStructureId() %>"
                                            data-department="<%= fee.getDepartmentId() %>"
                                            data-semester="<%= fee.getSemester() %>"
                                            data-year="<%= fee.getAcademicYear() %>"
                                            data-amount="<%= fee.getTotalFee() %>"
                                            data-description="<%= encodedDescription %>"
                                            onclick="editFee(this)">
                                            Edit
                                        </button>

                                        <form action="fee-structures" method="post"
                                            onsubmit="return confirm('Delete this fee structure?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="feeStructureId"
                                                value="<%= fee.getFeeStructureId() %>">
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
                                <td colspan="7" class="empty">
                                    No fee structures found. Add your first fee structure.
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </section>

        </div>
    </main>
</div>

<script>
function editFee(button) {
    const data = button.dataset;

    document.getElementById("formTitle").innerText = "Update Fee Structure";
    document.getElementById("action").value = "update";
    document.getElementById("feeStructureId").value = data.id;
    document.getElementById("departmentId").value = data.department;
    document.getElementById("semester").value = data.semester;
    document.getElementById("academicYear").value = data.year;
    document.getElementById("totalFee").value = data.amount;

    try {
        const decoded = atob(data.description);
        const bytes = Uint8Array.from(decoded, c => c.charCodeAt(0));
        document.getElementById("description").value =
            new TextDecoder().decode(bytes);
    } catch (error) {
        document.getElementById("description").value = "";
    }

    document.getElementById("saveBtn").innerText = "Update Fee Structure";
    window.scrollTo({ top: 0, behavior: "smooth" });
}

function resetForm() {
    document.querySelector(".content-grid form").reset();
    document.getElementById("formTitle").innerText = "Add Fee Structure";
    document.getElementById("action").value = "add";
    document.getElementById("feeStructureId").value = "";
    document.getElementById("saveBtn").innerText = "Save Fee Structure";
}

document.getElementById("searchInput").addEventListener("input", function() {
    const search = this.value.toLowerCase();

    document.querySelectorAll("#feeTable tbody tr").forEach(row => {
        row.style.display = row.innerText.toLowerCase().includes(search)
            ? "" : "none";
    });
});
</script>

</body>
</html>
