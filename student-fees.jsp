
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.StudentFee" %>
<%@ page import="com.college.model.User" %>
<%@ page import="com.college.model.Student" %>
<%@ page import="com.college.model.FeeStructure" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
    User loggedUser = (User) session.getAttribute("user");

    if (loggedUser == null || !"ADMIN".equals(loggedUser.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<StudentFee> fees =
        (List<StudentFee>) request.getAttribute("studentFees");

    List<Student> students =
        (List<Student>) request.getAttribute("students");

    List<FeeStructure> feeStructures =
        (List<FeeStructure>) request.getAttribute("feeStructures");

    int totalRecords = fees == null ? 0 : fees.size();
    double totalAmount = 0;
    double totalPaid = 0;
    double totalPending = 0;

    if (fees != null) {
        for (StudentFee fee : fees) {
            totalAmount += fee.getTotalAmount();
            totalPaid += fee.getPaidAmount();
            totalPending += fee.getPendingAmount();
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Student Fees | Campus+</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Arial, sans-serif;
    background: #f5f6fc;
    color: #292644;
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
    color: #aaa4c8;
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
    margin-bottom: 28px;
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
    grid-template-columns: repeat(4, minmax(0, 1fr));
    gap: 16px;
    margin-bottom: 24px;
}

.stat-card {
    background: white;
    padding: 21px;
    border-radius: 13px;
    border: 1px solid #eeedf5;
    box-shadow: 0 4px 15px #25234a0a;
}

.stat-card p {
    color: #85849a;
    font-size: 12px;
    margin-bottom: 12px;
}

.stat-card h2 {
    color: #30265e;
    font-size: 23px;
    overflow-wrap: anywhere;
}

.content-grid {
    display: grid;
    grid-template-columns: 340px minmax(0, 1fr);
    gap: 21px;
    align-items: start;
}

.panel {
    background: white;
    border-radius: 14px;
    padding: 23px;
    border: 1px solid #eeedf5;
    box-shadow: 0 4px 15px #25234a0a;
}

.panel h3 {
    color: #30265e;
    font-size: 18px;
    margin-bottom: 6px;
}

.subtitle {
    color: #9290a3;
    font-size: 12px;
    margin-bottom: 21px;
}

label {
    display: block;
    color: #55536e;
    font-size: 12px;
    font-weight: 600;
    margin: 15px 0 7px;
}

input, select {
    width: 100%;
    padding: 11px 12px;
    border: 1px solid #e3e1ed;
    border-radius: 8px;
    font-family: inherit;
    font-size: 13px;
    outline: none;
    background: white;
    color: #33314d;
}

input:focus, select:focus {
    border-color: #7664ce;
    box-shadow: 0 0 0 3px #7664ce18;
}

.btn {
    border: none;
    padding: 10px 13px;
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
    margin-top: 21px;
}

.form-actions button {
    flex: 1;
}

.table-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 12px;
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
    min-width: 1000px;
}

th {
    text-align: left;
    padding: 13px 11px;
    background: #f6f4fc;
    color: #625b83;
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: .4px;
}

td {
    padding: 13px 11px;
    border-bottom: 1px solid #f0eff5;
    font-size: 12px;
    color: #55536c;
}

tr:hover td {
    background: #fcfbff;
}

.amount {
    color: #30265e;
    font-weight: 700;
}

.status {
    display: inline-block;
    padding: 5px 9px;
    border-radius: 20px;
    background: #f0edff;
    color: #604eb0;
    font-weight: 600;
    white-space: nowrap;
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

@media(max-width: 1200px) {
    .stats {
        grid-template-columns: repeat(2, minmax(0, 1fr));
    }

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
        flex-direction: column;
        align-items: flex-start;
    }

    .stats {
        grid-template-columns: 1fr 1fr;
    }

    .panel {
        padding: 17px;
    }

    .search {
        max-width: 100%;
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
        <a href="fee-structures" class="nav-link">₹ Fee Structures</a>
        <a href="student-fees" class="nav-link active">▣ Student Fees</a>
        <a href="fee-payments" class="nav-link">▤ Fee Payments</a>

        <div class="menu-title">ACCOUNT</div>
        <a href="LogoutServlet" class="nav-link">↪ Logout</a>
    </aside>

    <main class="main">

        <div class="topbar">
            <div>
                <h1>Student Fee Management</h1>
                <p>Assign fees and track student payment balances.</p>
            </div>
            <div class="admin">Administrator</div>
        </div>

        <div class="stats">
            <div class="stat-card">
                <p>Total Fee Records</p>
                <h2><%= totalRecords %></h2>
            </div>

            <div class="stat-card">
                <p>Total Assigned</p>
                <h2>₹ <%= String.format("%,.2f", totalAmount) %></h2>
            </div>

            <div class="stat-card">
                <p>Total Collected</p>
                <h2>₹ <%= String.format("%,.2f", totalPaid) %></h2>
            </div>

            <div class="stat-card">
                <p>Total Pending</p>
                <h2>₹ <%= String.format("%,.2f", totalPending) %></h2>
            </div>
        </div>

        <div class="content-grid">

            <section class="panel">
                <h3 id="formTitle">Assign Fee to Student</h3>
                <p class="subtitle">Enter student fee assignment details.</p>

                <form action="student-fees" method="post" id="feeForm">

                    <input type="hidden" name="action" id="action" value="add">
                    <input type="hidden" name="studentFeeId" id="studentFeeId">

                    <label>Select Student</label>
                    <select name="studentId" id="studentId" required>
                        <option value="">Select Student</option>
                        <% if (students != null) {
                            for (Student student : students) { %>
                                <option value="<%= student.getStudentId() %>">
                                    <%= student.getFullName() %> -
                                    <%= student.getEnrollmentNumber() %>
                                </option>
                        <%  }
                           } %>
                    </select>

                    <label>Select Fee Structure</label>
                    <select name="feeStructureId" id="feeStructureId" required>
                        <option value="">Select Fee Structure</option>
                        <% if (feeStructures != null) {
                            for (FeeStructure structure : feeStructures) { %>
                                <option
                                    value="<%= structure.getFeeStructureId() %>"
                                    data-amount="<%= structure.getTotalFee() %>">
                                    <%= structure.getDepartmentName() %> -
                                    Semester <%= structure.getSemester() %> -
                                    <%= structure.getAcademicYear() %> -
                                    ₹<%= structure.getTotalFee() %>
                                </option>
                        <%  }
                           } %>
                    </select>

                    <label>Total Amount (₹)</label>
                    <input type="number" name="totalAmount" id="totalAmount"
                        min="0.01" step="0.01" required>

                    <label>Due Date</label>
                    <input type="date" name="dueDate" id="dueDate">

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary" id="saveBtn">
                            Save Fee Assignment
                        </button>

                        <button type="button" class="btn btn-light"
                            onclick="resetForm()">Clear</button>
                    </div>

                </form>
            </section>

            <section class="panel">

                <div class="table-heading">
                    <div>
                        <h3>Student Fee Records</h3>
                        <p class="subtitle">View and manage assigned student fees.</p>
                    </div>

                    <input type="text" class="search" id="searchInput"
                        placeholder="Search student or fee...">
                </div>

                <div class="table-wrap">
                    <table id="feeTable">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Student</th>
                                <th>Enrollment</th>
                                <th>Academic Year</th>
                                <th>Semester</th>
                                <th>Total</th>
                                <th>Paid</th>
                                <th>Pending</th>
                                <th>Status</th>
                                <th>Due Date</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>
                        <% if (fees != null && !fees.isEmpty()) {
                            for (StudentFee fee : fees) { %>
                            <tr>
                                <td><%= fee.getStudentFeeId() %></td>
                                <td><%= fee.getStudentName() %></td>
                                <td><%= fee.getEnrollmentNumber() %></td>
                                <td><%= fee.getAcademicYear() %></td>
                                <td><%= fee.getSemester() %></td>
                                <td class="amount">
                                    ₹<%= String.format("%,.2f", fee.getTotalAmount()) %>
                                </td>
                                <td>
                                    ₹<%= String.format("%,.2f", fee.getPaidAmount()) %>
                                </td>
                                <td>
                                    ₹<%= String.format("%,.2f", fee.getPendingAmount()) %>
                                </td>
                                <td><span class="status">
                                    <%= fee.getPaymentStatus() %>
                                </span></td>
                                <td>
                                    <%= fee.getDueDate() == null
                                        ? "-" : fee.getDueDate() %>
                                </td>
                                <td>
                                    <div class="actions">
                                        <button type="button" class="btn btn-edit"
                                            data-id="<%= fee.getStudentFeeId() %>"
                                            data-student="<%= fee.getStudentId() %>"
                                            data-structure="<%= fee.getFeeStructureId() %>"
                                            data-amount="<%= fee.getTotalAmount() %>"
                                            data-due="<%= fee.getDueDate() == null
                                                ? "" : fee.getDueDate() %>"
                                            onclick="editFee(this)">
                                            Edit
                                        </button>

                                        <form action="student-fees" method="post"
                                            onsubmit="return confirm('Delete this fee record?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="studentFeeId"
                                                value="<%= fee.getStudentFeeId() %>">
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
                                <td colspan="11" class="empty">
                                    No student fee records found.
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
const structureDropdown = document.getElementById("feeStructureId");
const amountInput = document.getElementById("totalAmount");

structureDropdown.addEventListener("change", function() {
    const selectedOption = this.options[this.selectedIndex];
    const amount = selectedOption.getAttribute("data-amount");

    if (amount) {
        amountInput.value = amount;
    }
});

function editFee(button) {
    const data = button.dataset;

    document.getElementById("formTitle").innerText = "Update Student Fee";
    document.getElementById("action").value = "update";
    document.getElementById("studentFeeId").value = data.id;
    document.getElementById("studentId").value = data.student;
    document.getElementById("feeStructureId").value = data.structure;
    document.getElementById("totalAmount").value = data.amount;
    document.getElementById("dueDate").value = data.due;

    document.getElementById("saveBtn").innerText = "Update Fee Assignment";

    window.scrollTo({ top: 0, behavior: "smooth" });
}

function resetForm() {
    document.getElementById("feeForm").reset();

    document.getElementById("formTitle").innerText = "Assign Fee to Student";
    document.getElementById("action").value = "add";
    document.getElementById("studentFeeId").value = "";
    document.getElementById("saveBtn").innerText = "Save Fee Assignment";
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
