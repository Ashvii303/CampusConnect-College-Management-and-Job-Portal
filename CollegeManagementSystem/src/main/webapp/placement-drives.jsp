
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.Base64,java.nio.charset.StandardCharsets" %>
<%@ page import="com.college.model.PlacementDrive" %>
<%@ page import="com.college.model.Company" %>
<%@ page import="com.college.model.Job" %>

<%!
    private String enc(String value) {
        if (value == null) return "";
        return Base64.getEncoder().encodeToString(
            value.getBytes(StandardCharsets.UTF_8)
        );
    }
%>

<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    String role = (String) session.getAttribute("userRole");

    if (!"ADMIN".equals(role) && !"PLACEMENT_OFFICER".equals(role)) {
        response.sendError(403, "Access denied.");
        return;
    }

    List<PlacementDrive> drives =
        (List<PlacementDrive>) request.getAttribute("drives");

    List<Company> companies =
        (List<Company>) request.getAttribute("companies");

    List<Job> jobs =
        (List<Job>) request.getAttribute("jobs");

    int totalDrives = drives == null ? 0 : drives.size();
    int upcoming = 0;
    int ongoing = 0;
    int completed = 0;

    if (drives != null) {
        for (PlacementDrive d : drives) {
            if ("UPCOMING".equalsIgnoreCase(String.valueOf(d.getStatus()))) upcoming++;
            if ("ONGOING".equalsIgnoreCase(String.valueOf(d.getStatus()))) ongoing++;
            if ("COMPLETED".equalsIgnoreCase(String.valueOf(d.getStatus()))) completed++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Placement Drives | Campus+</title>

<style>
*{box-sizing:border-box;margin:0;padding:0}

body{
    font-family:Arial,sans-serif;
    background:#f5f6fc;
    color:#20243a;
}

.layout{display:flex;min-height:100vh}

.sidebar{
    width:245px;
    background:#171936;
    color:white;
    padding:28px 18px;
    flex-shrink:0;
}

.brand{
    font-size:25px;
    font-weight:800;
    padding:5px 12px 35px;
}

.brand span{color:#a99aff}

.nav-title{
    color:#9295b4;
    font-size:11px;
    font-weight:bold;
    letter-spacing:1.5px;
    padding:10px 12px;
}

.nav a{
    display:block;
    text-decoration:none;
    color:#c7c8dc;
    padding:13px 14px;
    border-radius:9px;
    margin:5px 0;
    font-size:14px;
}

.nav a:hover,.nav a.active{
    background:#39345f;
    color:white;
}

.main{flex:1;min-width:0;padding:30px 35px}

.topbar{
    display:flex;
    justify-content:space-between;
    align-items:center;
    gap:15px;
    margin-bottom:28px;
}

.topbar h1{font-size:27px;color:#20243a}
.topbar p{color:#777b91;font-size:14px;margin-top:6px}

.role-badge{
    background:white;
    padding:11px 17px;
    border-radius:10px;
    font-size:13px;
    font-weight:bold;
    color:#5141a3;
    box-shadow:0 3px 12px #20243a0c;
}

.stats{
    display:grid;
    grid-template-columns:repeat(4,minmax(0,1fr));
    gap:16px;
    margin-bottom:25px;
}

.stat{
    background:white;
    padding:21px;
    border-radius:14px;
    box-shadow:0 4px 15px #20243a08;
}

.stat-icon{font-size:22px;margin-bottom:12px}
.stat-label{font-size:13px;color:#777b91}
.stat-value{font-size:27px;font-weight:800;margin-top:10px;color:#29244f}

.panel{
    background:white;
    padding:25px;
    border-radius:15px;
    margin-bottom:24px;
    box-shadow:0 4px 15px #20243a08;
}

.panel-header{margin-bottom:22px}
.panel-header h2{font-size:19px}
.panel-header p{font-size:13px;color:#85889b;margin-top:5px}

.form-grid{
    display:grid;
    grid-template-columns:repeat(2,minmax(0,1fr));
    gap:17px 20px;
}

.field.full{grid-column:1/-1}

label{
    display:block;
    font-size:13px;
    font-weight:600;
    margin-bottom:8px;
    color:#41445b;
}

input,select,textarea{
    width:100%;
    padding:12px 13px;
    border:1px solid #e0e1ec;
    border-radius:8px;
    font-size:14px;
    outline:none;
    background:#fcfcff;
    font-family:Arial,sans-serif;
}

input:focus,select:focus,textarea:focus{
    border-color:#7664d8;
    box-shadow:0 0 0 3px #7664d81a;
}

textarea{resize:vertical;min-height:90px}

.form-actions{
    display:flex;
    gap:10px;
    margin-top:21px;
    flex-wrap:wrap;
}

.btn{
    border:0;
    border-radius:8px;
    padding:11px 17px;
    cursor:pointer;
    font-size:13px;
    font-weight:bold;
}

.primary{background:#6654c8;color:white}
.primary:hover{background:#5140ad}
.secondary{background:#ececf5;color:#45445b}
.danger{background:#fff0f0;color:#d43b48}
.edit{background:#eeeaff;color:#5c49b7}

.toolbar{
    display:flex;
    justify-content:space-between;
    gap:15px;
    align-items:center;
    margin-bottom:18px;
}

.search{max-width:350px}
.hint{font-size:11px;color:#888}

.table-wrap{overflow-x:auto}

table{width:100%;border-collapse:collapse;min-width:1050px}

th{
    text-align:left;
    background:#f6f5fc;
    color:#77768d;
    font-size:11px;
    text-transform:uppercase;
    letter-spacing:.5px;
    padding:15px 12px;
}

td{
    padding:14px 12px;
    border-bottom:1px solid #f0f0f5;
    font-size:13px;
    color:#45475d;
}

.drive-name{font-weight:bold;color:#29244f}

.status{
    display:inline-block;
    padding:6px 10px;
    border-radius:20px;
    font-size:11px;
    font-weight:bold;
}

.upcoming{background:#eeeaff;color:#604bb8}
.ongoing{background:#e6f8ee;color:#18834b}
.completed{background:#eaf1ff;color:#315eaa}
.cancelled{background:#fff0f0;color:#cf4242}

.actions{display:flex;gap:7px;align-items:center}
.actions form{margin:0}
.actions .btn{padding:8px 11px;font-size:11px}

.empty{text-align:center;padding:35px;color:#85889b}

.back{
    display:inline-block;
    color:#6654c8;
    text-decoration:none;
    font-size:13px;
    font-weight:bold;
    margin-top:5px;
}

@media(max-width:1050px){
    .stats{grid-template-columns:repeat(2,minmax(0,1fr))}
}

@media(max-width:850px){
    .sidebar{width:200px}
    .main{padding:25px 20px}
}

@media(max-width:650px){
    .layout{display:block}
    .sidebar{width:100%;padding:15px}
    .brand{padding:5px 10px 15px}
    .nav{display:flex;overflow-x:auto;gap:5px}
    .nav-title{display:none}
    .nav a{white-space:nowrap}
    .main{padding:20px 14px}
    .stats{grid-template-columns:1fr 1fr}
    .form-grid{grid-template-columns:1fr}
    .field.full{grid-column:auto}
    .topbar{align-items:flex-start;flex-direction:column}
    .toolbar{align-items:stretch;flex-direction:column}
    .search{max-width:none}
}
</style>
</head>

<body>

<div class="layout">

<aside class="sidebar">
    <div class="brand">Campus<span>+</span></div>
    <div class="nav-title">PLACEMENT PANEL</div>

    <nav class="nav">
        <a href="dashboard.jsp">Dashboard</a>
        <a href="companies">Companies</a>
        <a href="jobs">Jobs</a>
        <a href="placement-drives" class="active">Placement Drives</a>
        <a href="applications">Applications</a>
        <a href="interview-schedules">Interviews</a>
    </nav>
</aside>

<main class="main">

    <div class="topbar">
        <div>
            <h1>Placement Drive Management</h1>
            <p>Organize company recruitment drives and student registrations.</p>
        </div>
        <div class="role-badge"><%= role.replace("_", " ") %></div>
    </div>

    <section class="stats">

        <div class="stat">
            <div class="stat-icon">🎯</div>
            <div class="stat-label">Total Placement Drives</div>
            <div class="stat-value"><%= totalDrives %></div>
        </div>

        <div class="stat">
            <div class="stat-icon">📅</div>
            <div class="stat-label">Upcoming Drives</div>
            <div class="stat-value"><%= upcoming %></div>
        </div>

        <div class="stat">
            <div class="stat-icon">🟢</div>
            <div class="stat-label">Ongoing Drives</div>
            <div class="stat-value"><%= ongoing %></div>
        </div>

        <div class="stat">
            <div class="stat-icon">✓</div>
            <div class="stat-label">Completed Drives</div>
            <div class="stat-value"><%= completed %></div>
        </div>

    </section>

    <section class="panel">

        <div class="panel-header">
            <h2 id="formTitle">Create Placement Drive</h2>
            <p>Enter company, job and recruitment schedule details.</p>
        </div>

        <form id="driveForm" action="placement-drives" method="post">

            <input type="hidden" name="action" id="action" value="add">
            <input type="hidden" name="driveId" id="driveId">

            <div class="form-grid">

                <div class="field">
                    <label>Company *</label>
                    <select name="companyId" id="companyId" required>
                        <option value="">Select Company</option>
                        <%
                            if (companies != null) {
                                for (Company company : companies) {
                        %>
                            <option value="<%= company.getCompanyId() %>">
                                <%= company.getCompanyName() %>
                            </option>
                        <%
                                }
                            }
                        %>
                    </select>
                </div>

                <div class="field">
                    <label>Drive Name *</label>
                    <input type="text" name="driveName" id="driveName" required
                           placeholder="e.g. Campus Recruitment 2027">
                </div>

                <div class="field">
                    <label>Related Job (Optional)</label>
                    <select name="jobId" id="jobId">
                        <option value="">No specific job</option>
                        <%
                            if (jobs != null) {
                                for (Job job : jobs) {
                        %>
                            <option value="<%= job.getJobId() %>">
                                <%= job.getJobTitle() %> - <%= job.getCompanyName() %>
                            </option>
                        <%
                                }
                            }
                        %>
                    </select>
                </div>

                <div class="field">
                    <label>Drive Date *</label>
                    <input type="date" name="driveDate" id="driveDate" required>
                </div>

                <div class="field">
                    <label>Registration Deadline *</label>
                    <input type="date" name="registrationDeadline"
                           id="registrationDeadline" required>
                </div>

                <div class="field">
                    <label>Venue *</label>
                    <input type="text" name="venue" id="venue" required
                           placeholder="Enter drive venue">
                </div>

                <div class="field">
                    <label>Drive Status *</label>
                    <select name="status" id="status" required>
                        <option value="UPCOMING">Upcoming</option>
                        <option value="ONGOING">Ongoing</option>
                        <option value="COMPLETED">Completed</option>
                        <option value="CANCELLED">Cancelled</option>
                    </select>
                </div>

                <div class="field full">
                    <label>Description</label>
                    <textarea name="description" id="description"
                              placeholder="Enter placement drive details..."></textarea>
                </div>

            </div>

            <div class="form-actions">
                <button type="submit" class="btn primary" id="submitBtn">
                    Create Drive
                </button>
                <button type="button" class="btn secondary" onclick="resetForm()">
                    Reset Form
                </button>
            </div>

        </form>

    </section>

    <section class="panel">

        <div class="panel-header">
            <h2>All Placement Drives</h2>
            <p>View and manage scheduled recruitment drives.</p>
        </div>

        <div class="toolbar">
            <input type="text" class="search" id="searchInput"
                   placeholder="Search drive, company, venue or status...">
            <span class="hint">Total: <%= totalDrives %> drives</span>
        </div>

        <div class="table-wrap">

            <table id="drivesTable">

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Drive Name</th>
                        <th>Company</th>
                        <th>Job</th>
                        <th>Drive Date</th>
                        <th>Registration Deadline</th>
                        <th>Venue</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>

                <tbody>

                <%
                    if (drives != null && !drives.isEmpty()) {
                        for (PlacementDrive drive : drives) {
                %>

                    <tr>
                        <td><%= drive.getDriveId() %></td>

                        <td class="drive-name"><%= drive.getDriveName() %></td>

                        <td><%= drive.getCompanyName() %></td>

                        <td>
                            <%= drive.getJobTitle() == null
                                ? "Not linked" : drive.getJobTitle() %>
                        </td>

                        <td><%= drive.getDriveDate() %></td>

                        <td><%= drive.getRegistrationDeadline() %></td>

                        <td><%= drive.getVenue() %></td>

                        <td>
                            <span class="status <%= String.valueOf(drive.getStatus()).toLowerCase() %>">
                                <%= drive.getStatus() %>
                            </span>
                        </td>

                        <td>
                            <div class="actions">

                                <button type="button" class="btn edit"
                                    data-id="<%= drive.getDriveId() %>"
                                    data-company="<%= drive.getCompanyId() %>"
                                    data-name="<%= enc(drive.getDriveName()) %>"
                                    data-job="<%= drive.getJobId() %>"
                                    data-date="<%= enc(String.valueOf(drive.getDriveDate())) %>"
                                    data-deadline="<%= enc(String.valueOf(drive.getRegistrationDeadline())) %>"
                                    data-venue="<%= enc(drive.getVenue()) %>"
                                    data-status="<%= enc(drive.getStatus()) %>"
                                    data-description="<%= enc(drive.getDescription()) %>"
                                    onclick="editDrive(this)">
                                    Edit
                                </button>

                                <form action="placement-drives" method="post"
                                      onsubmit="return confirm('Delete this drive?');">

                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="driveId"
                                           value="<%= drive.getDriveId() %>">

                                    <button type="submit" class="btn danger">
                                        Delete
                                    </button>

                                </form>

                            </div>
                        </td>
                    </tr>

                <%
                        }
                    } else {
                %>

                    <tr>
                        <td colspan="9" class="empty">
                            No placement drives available.
                        </td>
                    </tr>

                <%
                    }
                %>

                </tbody>
            </table>

        </div>
    </section>

    <a href="dashboard.jsp" class="back">← Back to Dashboard</a>

</main>
</div>

<script>
function decodeValue(value) {
    if (!value) return "";

    try {
        const binary = atob(value);
        const bytes = Uint8Array.from(binary, c => c.charCodeAt(0));
        return new TextDecoder().decode(bytes);
    } catch (e) {
        return "";
    }
}

function editDrive(button) {
    const d = button.dataset;

    document.getElementById("action").value = "update";
    document.getElementById("driveId").value = d.id;
    document.getElementById("companyId").value = d.company;
    document.getElementById("driveName").value = decodeValue(d.name);
    document.getElementById("jobId").value =
        d.job === "0" || d.job === "null" ? "" : d.job;
    document.getElementById("driveDate").value = decodeValue(d.date);
    document.getElementById("registrationDeadline").value = decodeValue(d.deadline);
    document.getElementById("venue").value = decodeValue(d.venue);
    document.getElementById("status").value = decodeValue(d.status);
    document.getElementById("description").value = decodeValue(d.description);

    document.getElementById("formTitle").innerText = "Update Placement Drive";
    document.getElementById("submitBtn").innerText = "Update Drive";

    window.scrollTo({top: 0, behavior: "smooth"});
}

function resetForm() {
    document.getElementById("driveForm").reset();

    document.getElementById("action").value = "add";
    document.getElementById("driveId").value = "";

    document.getElementById("formTitle").innerText = "Create Placement Drive";
    document.getElementById("submitBtn").innerText = "Create Drive";
}

document.getElementById("searchInput").addEventListener("input", function() {
    const query = this.value.toLowerCase();

    document.querySelectorAll("#drivesTable tbody tr").forEach(row => {
        row.style.display =
            row.innerText.toLowerCase().includes(query) ? "" : "none";
    });
});
</script>

</body>
</html>
