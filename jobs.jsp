
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.util.Base64,java.nio.charset.StandardCharsets" %>
<%@ page import="com.college.model.Job" %>
<%@ page import="com.college.model.Company" %>

<%!
    private String enc(String value) {
        if (value == null) return "";
        return Base64.getEncoder().encodeToString(
            value.getBytes(StandardCharsets.UTF_8)
        );
    }

    private String enc(Object value) {
        return value == null ? "" : enc(value.toString());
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

    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
    List<Company> companies = (List<Company>) request.getAttribute("companies");

    int totalJobs = jobs == null ? 0 : jobs.size();
    int openJobs = 0;
    int closedJobs = 0;
    int internshipJobs = 0;

    if (jobs != null) {
        for (Job j : jobs) {
            if ("OPEN".equalsIgnoreCase(String.valueOf(j.getStatus()))) openJobs++;
            if ("CLOSED".equalsIgnoreCase(String.valueOf(j.getStatus()))) closedJobs++;
            if ("INTERNSHIP".equalsIgnoreCase(String.valueOf(j.getJobType()))) internshipJobs++;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Job Management | Campus+</title>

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

textarea{resize:vertical;min-height:85px}

.hint{font-size:11px;color:#888;margin-top:6px}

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
.table-wrap{overflow-x:auto}

table{width:100%;border-collapse:collapse;min-width:1100px}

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

.job-title{font-weight:bold;color:#29244f}

.status{
    display:inline-block;
    padding:6px 10px;
    border-radius:20px;
    font-size:11px;
    font-weight:bold;
}

.open{background:#e6f8ee;color:#18834b}
.closed{background:#fff0f0;color:#cf4242}
.fulltime{background:#eeeaff;color:#604bb8}
.internship{background:#fff4df;color:#a46a12}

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
        <a href="jobs" class="active">Jobs</a>
        <a href="placement-drives">Placement Drives</a>
        <a href="applications">Applications</a>
        <a href="interview-schedules">Interviews</a>
    </nav>
</aside>

<main class="main">

    <div class="topbar">
        <div>
            <h1>Job Management</h1>
            <p>Create and manage job opportunities for students.</p>
        </div>
        <div class="role-badge"><%= role.replace("_", " ") %></div>
    </div>

    <section class="stats">
        <div class="stat">
            <div class="stat-icon">💼</div>
            <div class="stat-label">Total Job Postings</div>
            <div class="stat-value"><%= totalJobs %></div>
        </div>

        <div class="stat">
            <div class="stat-icon">🟢</div>
            <div class="stat-label">Open Jobs</div>
            <div class="stat-value"><%= openJobs %></div>
        </div>

        <div class="stat">
            <div class="stat-icon">🔴</div>
            <div class="stat-label">Closed Jobs</div>
            <div class="stat-value"><%= closedJobs %></div>
        </div>

        <div class="stat">
            <div class="stat-icon">🎓</div>
            <div class="stat-label">Internship Opportunities</div>
            <div class="stat-value"><%= internshipJobs %></div>
        </div>
    </section>

    <section class="panel">
        <div class="panel-header">
            <h2 id="formTitle">Add New Job</h2>
            <p>Create a new job posting and define student eligibility.</p>
        </div>

        <form id="jobForm" action="jobs" method="post">

            <input type="hidden" name="action" id="action" value="add">
            <input type="hidden" name="jobId" id="jobId">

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
                    <label>Job Title *</label>
                    <input type="text" name="jobTitle" id="jobTitle" required>
                </div>

                <div class="field">
                    <label>Job Type *</label>
                    <select name="jobType" id="jobType" required>
                        <option value="FULL_TIME">Full Time</option>
                        <option value="INTERNSHIP">Internship</option>
                    </select>
                </div>

                <div class="field">
                    <label>Minimum CGPA *</label>
                    <input type="number" name="minimumCgpa" id="minimumCgpa"
                           min="0" max="10" step="0.01" required>
                </div>

                <div class="field">
                    <label>Eligible Branch *</label>
                    <input type="text" name="eligibleBranch" id="eligibleBranch"
                           placeholder="Computer Engineering, IT..." required>
                </div>

                <div class="field">
                    <label>Package Amount (Annual INR) *</label>
                    <input type="number" name="packageAmount" id="packageAmount"
                           min="0" step="0.01" required>
                </div>

                <div class="field">
                    <label>Application Deadline *</label>
                    <input type="date" name="applicationDeadline"
                           id="applicationDeadline" required>
                </div>

                <div class="field">
                    <label>Job Status *</label>
                    <select name="status" id="status" required>
                        <option value="OPEN">Open</option>
                        <option value="CLOSED">Closed</option>
                    </select>
                </div>

                <div class="field">
                    <label>Required Skills *</label>
                    <textarea name="requiredSkills" id="requiredSkills"
                              placeholder="Java, SQL, HTML, CSS..." required></textarea>
                </div>

                <div class="field">
                    <label>Job Description *</label>
                    <textarea name="jobDescription" id="jobDescription"
                              placeholder="Enter job responsibilities and requirements..."
                              required></textarea>
                </div>

            </div>

            <div class="form-actions">
                <button type="submit" class="btn primary" id="submitBtn">Add Job</button>
                <button type="button" class="btn secondary" onclick="resetForm()">Reset Form</button>
            </div>

        </form>
    </section>

    <section class="panel">

        <div class="panel-header">
            <h2>Available Job Postings</h2>
            <p>View, update, and remove job opportunities.</p>
        </div>

        <div class="toolbar">
            <input type="text" class="search" id="searchInput"
                   placeholder="Search job, company, branch or status...">
            <span class="hint">Total: <%= totalJobs %> postings</span>
        </div>

        <div class="table-wrap">
            <table id="jobsTable">

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Company</th>
                        <th>Job Title</th>
                        <th>Type</th>
                        <th>Min CGPA</th>
                        <th>Eligible Branch</th>
                        <th>Package (INR)</th>
                        <th>Deadline</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>

                <tbody>
                <%
                    if (jobs != null && !jobs.isEmpty()) {
                        for (Job job : jobs) {
                %>
                    <tr>
                        <td><%= job.getJobId() %></td>

                        <td><%= job.getCompanyName() %></td>

                        <td class="job-title"><%= job.getJobTitle() %></td>

                        <td>
                            <span class="status <%= "INTERNSHIP".equalsIgnoreCase(String.valueOf(job.getJobType())) ? "internship" : "fulltime" %>">
                                <%= job.getJobType() %>
                            </span>
                        </td>

                        <td><%= job.getMinimumCgpa() %></td>

                        <td><%= job.getEligibleBranch() %></td>

                        <td>₹<%= String.format("%,.2f", job.getPackageAmount()) %></td>

                        <td><%= job.getApplicationDeadline() %></td>

                        <td>
                            <span class="status <%= "OPEN".equalsIgnoreCase(String.valueOf(job.getStatus())) ? "open" : "closed" %>">
                                <%= job.getStatus() %>
                            </span>
                        </td>

                        <td>
                            <div class="actions">

                                <button type="button" class="btn edit"
                                    data-id="<%= job.getJobId() %>"
                                    data-company="<%= job.getCompanyId() %>"
                                    data-title="<%= enc(job.getJobTitle()) %>"
                                    data-type="<%= enc(job.getJobType()) %>"
                                    data-cgpa="<%= enc(job.getMinimumCgpa()) %>"
                                    data-branch="<%= enc(job.getEligibleBranch()) %>"
                                    data-amount="<%= enc(job.getPackageAmount()) %>"
                                    data-deadline="<%= enc(job.getApplicationDeadline()) %>"
                                    data-status="<%= enc(job.getStatus()) %>"
                                    data-skills="<%= enc(job.getRequiredSkills()) %>"
                                    data-description="<%= enc(job.getJobDescription()) %>"
                                    onclick="editJob(this)">
                                    Edit
                                </button>

                                <form action="jobs" method="post"
                                      onsubmit="return confirm('Delete this job?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="jobId"
                                           value="<%= job.getJobId() %>">
                                    <button type="submit" class="btn danger">Delete</button>
                                </form>

                            </div>
                        </td>
                    </tr>
                <%
                        }
                    } else {
                %>
                    <tr>
                        <td colspan="10" class="empty">No job postings available.</td>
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

function editJob(button) {
    const d = button.dataset;

    document.getElementById("action").value = "update";
    document.getElementById("jobId").value = d.id;
    document.getElementById("companyId").value = d.company;
    document.getElementById("jobTitle").value = decodeValue(d.title);
    document.getElementById("jobType").value = decodeValue(d.type);
    document.getElementById("minimumCgpa").value = decodeValue(d.cgpa);
    document.getElementById("eligibleBranch").value = decodeValue(d.branch);
    document.getElementById("packageAmount").value = decodeValue(d.amount);
    document.getElementById("applicationDeadline").value = decodeValue(d.deadline);
    document.getElementById("status").value = decodeValue(d.status);
    document.getElementById("requiredSkills").value = decodeValue(d.skills);
    document.getElementById("jobDescription").value = decodeValue(d.description);

    document.getElementById("formTitle").innerText = "Update Job";
    document.getElementById("submitBtn").innerText = "Update Job";

    window.scrollTo({top: 0, behavior: "smooth"});
}

function resetForm() {
    document.getElementById("jobForm").reset();

    document.getElementById("action").value = "add";
    document.getElementById("jobId").value = "";

    document.getElementById("formTitle").innerText = "Add New Job";
    document.getElementById("submitBtn").innerText = "Add Job";
}

document.getElementById("searchInput").addEventListener("input", function() {
    const query = this.value.toLowerCase();

    document.querySelectorAll("#jobsTable tbody tr").forEach(row => {
        row.style.display =
            row.innerText.toLowerCase().includes(query) ? "" : "none";
    });
});
</script>

</body>
</html>
