
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Application" %>

<%
    String role = (String) session.getAttribute("userRole");

    if (role == null ||
        (!role.equals("ADMIN") &&
         !role.equals("PLACEMENT_OFFICER") &&
         !role.equals("STUDENT"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Application> applications =
        (List<Application>) request.getAttribute("applications");

    boolean canUpdate =
        role.equals("ADMIN") || role.equals("PLACEMENT_OFFICER");

    int totalApplications = applications == null ? 0 : applications.size();
    int shortlisted = 0;
    int selected = 0;
    int rejected = 0;

    if (applications != null) {
        for (Application app : applications) {
            if ("SHORTLISTED".equals(app.getApplicationStatus())) shortlisted++;
            if ("SELECTED".equals(app.getApplicationStatus())) selected++;
            if ("REJECTED".equals(app.getApplicationStatus())) rejected++;
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Applications | Campus+</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Arial, sans-serif;
    background: #f5f6fc;
    color: #252746;
}

.layout {
    display: flex;
    min-height: 100vh;
}

.sidebar {
    width: 245px;
    background: linear-gradient(180deg, #211b49, #34276d);
    color: white;
    padding: 30px 20px;
    flex-shrink: 0;
}

.brand {
    font-size: 25px;
    font-weight: 800;
    margin-bottom: 45px;
    letter-spacing: .5px;
}

.brand span {
    color: #b9a8ff;
}

.nav-label {
    font-size: 11px;
    color: #bcb5df;
    text-transform: uppercase;
    letter-spacing: 1.5px;
    margin: 20px 10px 12px;
}

.nav-link {
    display: block;
    text-decoration: none;
    color: #dedaf4;
    padding: 13px 14px;
    margin-bottom: 7px;
    border-radius: 10px;
    font-size: 14px;
    transition: .2s;
}

.nav-link:hover,
.nav-link.active {
    background: rgba(255,255,255,.15);
    color: white;
}

.main {
    flex: 1;
    min-width: 0;
    padding: 32px 38px;
}

.topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 30px;
}

.topbar h1 {
    font-size: 27px;
    color: #252746;
}

.topbar p {
    color: #85869c;
    margin-top: 6px;
    font-size: 13px;
}

.role-tag {
    background: #eeeaff;
    color: #5943a8;
    padding: 9px 15px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 700;
}

.stats {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    gap: 18px;
    margin-bottom: 28px;
}

.stat-card {
    background: white;
    padding: 22px;
    border-radius: 15px;
    box-shadow: 0 5px 20px rgba(40,35,90,.05);
    border: 1px solid #eeedf5;
}

.stat-card p {
    color: #85869c;
    font-size: 13px;
    margin-bottom: 12px;
}

.stat-card h2 {
    font-size: 27px;
    color: #29264d;
}

.stat-icon {
    font-size: 21px;
    margin-bottom: 12px;
}

.content-card {
    background: white;
    border-radius: 16px;
    padding: 25px;
    box-shadow: 0 5px 20px rgba(40,35,90,.05);
    border: 1px solid #eeedf5;
}

.card-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 22px;
}

.card-heading h2 {
    font-size: 19px;
    color: #29264d;
}

.card-heading p {
    font-size: 12px;
    color: #9292a5;
    margin-top: 5px;
}

.search-box {
    width: 260px;
    max-width: 100%;
    padding: 11px 14px;
    border: 1px solid #e5e3ef;
    border-radius: 9px;
    outline: none;
    font-size: 13px;
}

.search-box:focus {
    border-color: #7761d5;
    box-shadow: 0 0 0 3px rgba(119,97,213,.1);
}

.table-wrap {
    width: 100%;
    overflow-x: auto;
}

table {
    width: 100%;
    border-collapse: collapse;
    min-width: 850px;
}

th {
    background: #f7f6fc;
    color: #77758e;
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: .6px;
    padding: 15px 13px;
    text-align: left;
    white-space: nowrap;
}

td {
    padding: 16px 13px;
    border-bottom: 1px solid #f0eff5;
    font-size: 13px;
    color: #44445c;
    vertical-align: middle;
}

tbody tr:hover {
    background: #faf9ff;
}

.student-name {
    font-weight: 700;
    color: #302b59;
}

.sub-text {
    color: #9292a5;
    font-size: 11px;
    margin-top: 4px;
}

.status {
    display: inline-block;
    padding: 6px 11px;
    border-radius: 20px;
    font-size: 10px;
    font-weight: 800;
    letter-spacing: .3px;
}

.APPLIED {
    background: #e9efff;
    color: #4164c8;
}

.SHORTLISTED {
    background: #fff3d9;
    color: #a66b0b;
}

.REJECTED {
    background: #ffe8e9;
    color: #c34450;
}

.SELECTED {
    background: #e0f7eb;
    color: #208454;
}

.update-form {
    display: flex;
    align-items: center;
    gap: 7px;
}

select {
    padding: 8px 9px;
    border: 1px solid #e4e2ed;
    border-radius: 8px;
    background: white;
    outline: none;
    font-size: 11px;
    color: #46435f;
}

button {
    background: #6650c8;
    color: white;
    border: none;
    border-radius: 8px;
    padding: 9px 12px;
    cursor: pointer;
    font-size: 11px;
    font-weight: 700;
    transition: .2s;
}

button:hover {
    background: #4d3aa9;
}

.empty {
    text-align: center;
    padding: 45px 15px;
    color: #9292a5;
}

.empty-icon {
    font-size: 35px;
    margin-bottom: 12px;
}

.back-link {
    color: #6650c8;
    text-decoration: none;
    font-size: 13px;
    font-weight: 600;
}

.back-link:hover {
    text-decoration: underline;
}

@media(max-width: 1050px) {
    .stats {
        grid-template-columns: repeat(2, 1fr);
    }
    .main {
        padding: 25px;
    }
}

@media(max-width: 700px) {
    .layout {
        display: block;
    }

    .sidebar {
        width: 100%;
        padding: 18px;
    }

    .brand {
        margin-bottom: 15px;
    }

    .nav-label {
        display: none;
    }

    .nav-link {
        display: inline-block;
        padding: 9px 11px;
        margin: 3px;
    }

    .main {
        padding: 20px 14px;
    }

    .topbar {
        align-items: flex-start;
    }

    .topbar h1 {
        font-size: 22px;
    }

    .stats {
        gap: 10px;
    }

    .stat-card {
        padding: 15px;
    }

    .stat-card h2 {
        font-size: 22px;
    }

    .content-card {
        padding: 15px;
    }

    .card-heading {
        align-items: flex-start;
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

        <div class="nav-label">Navigation</div>
        <a href="dashboard.jsp" class="nav-link">⌂ Dashboard</a>
        <a href="jobs" class="nav-link">▣ Jobs</a>
        <a href="placement-drives" class="nav-link">◷ Placement Drives</a>
        <a href="applications" class="nav-link active">▤ Applications</a>
        <a href="interview-schedules" class="nav-link">▣ Interviews</a>

        <div class="nav-label">Account</div>
        <a href="logout" class="nav-link">↪ Logout</a>
    </aside>

    <main class="main">

        <div class="topbar">
            <div>
                <h1><%= canUpdate ? "Application Management" : "My Applications" %></h1>
                <p>Track and manage placement applications.</p>
            </div>
            <span class="role-tag"><%= role.replace("_", " ") %></span>
        </div>

        <div style="margin-bottom:22px;">
            <a href="dashboard.jsp" class="back-link">← Back to Dashboard</a>
        </div>

        <section class="stats">

            <div class="stat-card">
                <div class="stat-icon">📋</div>
                <p>Total Applications</p>
                <h2><%= totalApplications %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon">⏳</div>
                <p>Shortlisted</p>
                <h2><%= shortlisted %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon">🏆</div>
                <p>Selected</p>
                <h2><%= selected %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon">✕</div>
                <p>Rejected</p>
                <h2><%= rejected %></h2>
            </div>

        </section>

        <section class="content-card">

            <div class="card-heading">
                <div>
                    <h2>Application Records</h2>
                    <p>View application details and current status.</p>
                </div>

                <input
                    type="text"
                    id="searchInput"
                    class="search-box"
                    placeholder="Search applications..."
                    onkeyup="searchApplications()">
            </div>

            <div class="table-wrap">
                <table id="applicationTable">

                    <thead>
                        <tr>
                            <% if (canUpdate) { %>
                                <th>Student</th>
                                <th>Enrollment No.</th>
                            <% } %>

                            <th>Job Title</th>
                            <th>Company</th>
                            <th>Application Date</th>
                            <th>Status</th>

                            <% if (canUpdate) { %>
                                <th>Update Status</th>
                            <% } %>
                        </tr>
                    </thead>

                    <tbody>

                    <%
                        if (applications != null && !applications.isEmpty()) {
                            for (Application app : applications) {
                                String appStatus = app.getApplicationStatus();
                    %>

                        <tr>
                            <% if (canUpdate) { %>
                                <td>
                                    <div class="student-name"><%= app.getStudentName() %></div>
                                </td>

                                <td><%= app.getEnrollmentNumber() %></td>
                            <% } %>

                            <td>
                                <div class="student-name"><%= app.getJobTitle() %></div>
                            </td>

                            <td><%= app.getCompanyName() %></td>

                            <td><%= app.getApplicationDate() %></td>

                            <td>
                                <span class="status <%= appStatus %>">
                                    <%= appStatus %>
                                </span>
                            </td>

                            <% if (canUpdate) { %>
                                <td>
                                    <form action="applications" method="post" class="update-form">

                                        <input type="hidden"
                                               name="action"
                                               value="updateStatus">

                                        <input type="hidden"
                                               name="applicationId"
                                               value="<%= app.getApplicationId() %>">

                                        <select name="status" required>
                                            <option value="APPLIED"
                                                <%= "APPLIED".equals(appStatus) ? "selected" : "" %>>
                                                Applied
                                            </option>

                                            <option value="SHORTLISTED"
                                                <%= "SHORTLISTED".equals(appStatus) ? "selected" : "" %>>
                                                Shortlisted
                                            </option>

                                            <option value="REJECTED"
                                                <%= "REJECTED".equals(appStatus) ? "selected" : "" %>>
                                                Rejected
                                            </option>

                                            <option value="SELECTED"
                                                <%= "SELECTED".equals(appStatus) ? "selected" : "" %>>
                                                Selected
                                            </option>
                                        </select>

                                        <button type="submit">Update</button>

                                    </form>
                                </td>
                            <% } %>

                        </tr>

                    <%
                            }
                        } else {
                    %>

                        <tr>
                            <td colspan="<%= canUpdate ? 7 : 4 %>" class="empty">
                                <div class="empty-icon">📭</div>
                                <strong>No applications found</strong>
                                <p style="margin-top:7px;font-size:12px;">
                                    Applications will appear here when available.
                                </p>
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
function searchApplications() {
    const input = document.getElementById("searchInput");
    const filter = input.value.toLowerCase();
    const rows = document.querySelectorAll("#applicationTable tbody tr");

    rows.forEach(function(row) {
        row.style.display =
            row.innerText.toLowerCase().includes(filter) ? "" : "none";
    });
}
</script>

</body>
</html>
