
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.FeePayment" %>
<%@ page import="com.college.model.User" %>
<%@ page import="com.college.model.StudentFee" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
    User loggedUser = (User) session.getAttribute("user");

    if (loggedUser == null || !"ADMIN".equals(loggedUser.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<FeePayment> payments =
        (List<FeePayment>) request.getAttribute("payments");

    List<StudentFee> studentFees =
        (List<StudentFee>) request.getAttribute("studentFees");

    int totalPayments = payments == null ? 0 : payments.size();
    double totalCollected = 0;

    if (payments != null) {
        for (FeePayment payment : payments) {
            totalCollected += payment.getAmount();
        }
    }

    int pendingRecords = 0;
    if (studentFees != null) {
        for (StudentFee fee : studentFees) {
            if (fee.getPendingAmount() > 0) {
                pendingRecords++;
            }
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Fee Payments | Campus+</title>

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
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 17px;
    margin-bottom: 24px;
}

.stat-card {
    background: white;
    padding: 22px;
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
    font-size: 24px;
    overflow-wrap: anywhere;
}

.panel {
    background: white;
    border-radius: 14px;
    padding: 24px;
    border: 1px solid #eeedf5;
    box-shadow: 0 4px 15px #25234a0a;
    margin-bottom: 22px;
}

.panel h3 {
    color: #30265e;
    font-size: 18px;
    margin-bottom: 6px;
}

.subtitle {
    color: #9290a3;
    font-size: 12px;
    margin-bottom: 22px;
}

.form-grid {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 5px 20px;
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
    padding: 12px 18px;
    border-radius: 8px;
    cursor: pointer;
    font-weight: 600;
    font-size: 13px;
    transition: .2s;
}

.btn-primary {
    background: #5948a8;
    color: white;
    margin-top: 20px;
}

.btn-primary:hover {
    background: #44348d;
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
    max-width: 250px;
}

.table-wrap {
    overflow-x: auto;
}

table {
    width: 100%;
    border-collapse: collapse;
    min-width: 800px;
}

th {
    text-align: left;
    padding: 14px 12px;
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

.amount {
    color: #188454;
    font-weight: 700;
}

.method {
    display: inline-block;
    background: #f0edff;
    color: #604eb0;
    padding: 5px 9px;
    border-radius: 20px;
    font-weight: 600;
    white-space: nowrap;
}

.empty {
    text-align: center;
    padding: 30px;
    color: #9693a8;
}

@media(max-width: 850px) {
    .stats {
        grid-template-columns: 1fr 1fr;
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
        grid-template-columns: 1fr;
    }

    .form-grid {
        grid-template-columns: 1fr;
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
        <a href="student-fees" class="nav-link">▣ Student Fees</a>
        <a href="fee-payments" class="nav-link active">▤ Fee Payments</a>

        <div class="menu-title">ACCOUNT</div>
        <a href="LogoutServlet" class="nav-link">↪ Logout</a>
    </aside>

    <main class="main">

        <div class="topbar">
            <div>
                <h1>Fee Payment Management</h1>
                <p>Record student payments and review transaction history.</p>
            </div>
            <div class="admin">Administrator</div>
        </div>

        <div class="stats">
            <div class="stat-card">
                <p>Total Transactions</p>
                <h2><%= totalPayments %></h2>
            </div>

            <div class="stat-card">
                <p>Total Amount Collected</p>
                <h2>₹ <%= String.format("%,.2f", totalCollected) %></h2>
            </div>

            <div class="stat-card">
                <p>Fee Records with Pending Balance</p>
                <h2><%= pendingRecords %></h2>
            </div>
        </div>

        <section class="panel">
            <h3>Record New Payment</h3>
            <p class="subtitle">Enter the payment details to record a transaction.</p>

            <form action="fee-payments" method="post" id="paymentForm">

                <div class="form-grid">

                    <div>
                        <label>Select Student Fee Record</label>
                        <select name="studentFeeId" id="studentFeeId" required>
                            <option value="">Select Student Fee</option>

                            <% if (studentFees != null) {
                                for (StudentFee fee : studentFees) {
                                    if (fee.getPendingAmount() > 0) { %>

                                <option value="<%= fee.getStudentFeeId() %>">
                                    <%= fee.getStudentName() %> -
                                    <%= fee.getEnrollmentNumber() %> -
                                    Pending: ₹<%= String.format("%,.2f", fee.getPendingAmount()) %>
                                </option>

                            <%  }
                                }
                            } %>
                        </select>
                    </div>

                    <div>
                        <label>Payment Amount (₹)</label>
                        <input type="number" name="amount"
                            min="0.01" step="0.01"
                            placeholder="Enter payment amount" required>
                    </div>

                    <div>
                        <label>Payment Date</label>
                        <input type="date" name="paymentDate" id="paymentDate" required>
                    </div>

                    <div>
                        <label>Payment Method</label>
                        <select name="paymentMethod" required>
                            <option value="">Select Payment Method</option>
                            <option value="CASH">Cash</option>
                            <option value="UPI">UPI</option>
                            <option value="CARD">Card</option>
                            <option value="BANK_TRANSFER">Bank Transfer</option>
                        </select>
                    </div>

                    <div>
                        <label>Transaction Reference</label>
                        <input type="text" name="transactionReference"
                            maxlength="100"
                            placeholder="Enter transaction ID (if applicable)">
                    </div>

                </div>

                <button type="submit" class="btn btn-primary">
                    Record Payment
                </button>

            </form>
        </section>

        <section class="panel">

            <div class="table-heading">
                <div>
                    <h3>Payment History</h3>
                    <p class="subtitle">View all recorded student transactions.</p>
                </div>

                <input type="text" class="search" id="searchInput"
                    placeholder="Search payment records...">
            </div>

            <div class="table-wrap">
                <table id="paymentTable">
                    <thead>
                        <tr>
                            <th>Payment ID</th>
                            <th>Student Name</th>
                            <th>Enrollment Number</th>
                            <th>Amount</th>
                            <th>Payment Date</th>
                            <th>Payment Method</th>
                            <th>Transaction Reference</th>
                        </tr>
                    </thead>

                    <tbody>
                    <% if (payments != null && !payments.isEmpty()) {
                        for (FeePayment payment : payments) { %>
                        <tr>
                            <td><%= payment.getPaymentId() %></td>
                            <td><%= payment.getStudentName() %></td>
                            <td><%= payment.getEnrollmentNumber() %></td>
                            <td class="amount">
                                ₹<%= String.format("%,.2f", payment.getAmount()) %>
                            </td>
                            <td><%= payment.getPaymentDate() %></td>
                            <td>
                                <span class="method">
                                    <%= payment.getPaymentMethod() %>
                                </span>
                            </td>
                            <td>
                                <%= payment.getTransactionReference() == null
                                    ? "-" : payment.getTransactionReference() %>
                            </td>
                        </tr>
                    <%  }
                       } else { %>
                        <tr>
                            <td colspan="7" class="empty">
                                No payment records found.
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
document.getElementById("searchInput").addEventListener("input", function() {
    const search = this.value.toLowerCase();

    document.querySelectorAll("#paymentTable tbody tr").forEach(row => {
        row.style.display = row.innerText.toLowerCase().includes(search)
            ? "" : "none";
    });
});
</script>

</body>
</html>
