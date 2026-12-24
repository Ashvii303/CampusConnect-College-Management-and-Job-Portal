
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.nio.charset.StandardCharsets" %>
<%@ page import="com.college.model.Company" %>

<%!
    private String enc(String value) {
        if (value == null) return "";
        return Base64.getEncoder().encodeToString(value.getBytes(StandardCharsets.UTF_8));
    }
%>

<%
    if (session.getAttribute("userRole") == null ||
        !"ADMIN".equals(session.getAttribute("userRole"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Company> companies =
        (List<Company>) request.getAttribute("companies");

    int totalCompanies = companies == null ? 0 : companies.size();
    int activeIndustries = 0;

    if (companies != null) {
        java.util.Set<String> industries = new java.util.HashSet<>();
        for (Company c : companies) {
            if (c.getIndustry() != null && !c.getIndustry().trim().isEmpty()) {
                industries.add(c.getIndustry().trim().toLowerCase());
            }
        }
        activeIndustries = industries.size();
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Company Management | Campus+</title>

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

.admin{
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
    grid-template-columns:repeat(3,minmax(0,1fr));
    gap:18px;
    margin-bottom:25px;
}

.stat{
    background:white;
    padding:22px;
    border-radius:14px;
    box-shadow:0 4px 15px #20243a08;
}

.stat-label{font-size:13px;color:#777b91}
.stat-value{font-size:28px;font-weight:800;margin-top:12px;color:#29244f}
.stat-icon{font-size:22px;margin-bottom:12px}

.panel{
    background:white;
    padding:25px;
    border-radius:15px;
    margin-bottom:24px;
    box-shadow:0 4px 15px #20243a08;
}

.panel-header{
    display:flex;
    justify-content:space-between;
    align-items:center;
    gap:12px;
    margin-bottom:22px;
}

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

input,textarea{
    width:100%;
    padding:12px 13px;
    border:1px solid #e0e1ec;
    border-radius:8px;
    font-size:14px;
    outline:none;
    background:#fcfcff;
    font-family:Arial,sans-serif;
}

input:focus,textarea:focus{
    border-color:#7664d8;
    box-shadow:0 0 0 3px #7664d81a;
}

textarea{resize:vertical}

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

.search{max-width:320px}

.table-wrap{overflow-x:auto}

table{width:100%;border-collapse:collapse;min-width:850px}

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
    padding:15px 12px;
    border-bottom:1px solid #f0f0f5;
    font-size:13px;
    color:#45475d;
}

.company-name{font-weight:bold;color:#29244f}
.email{color:#777b91}
.industry-tag{
    display:inline-block;
    background:#f0edff;
    color:#604bb8;
    padding:6px 10px;
    border-radius:20px;
    font-size:11px;
    font-weight:bold;
}

.actions{display:flex;gap:7px;align-items:center}
.actions form{margin:0}
.actions .btn{padding:8px 11px;font-size:11px}

.empty{
    text-align:center;
    padding:35px;
    color:#85889b;
}

.back{
    display:inline-block;
    color:#6654c8;
    text-decoration:none;
    font-size:13px;
    font-weight:bold;
    margin-top:5px;
}

@media(max-width:900px){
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
    .stats{grid-template-columns:1fr}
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
    <div class="nav-title">ADMIN PANEL</div>
    <nav class="nav">
        <a href="dashboard.jsp">Dashboard</a>
        <a href="departments">Departments</a>
        <a href="students">Students</a>
        <a href="faculty">Faculty</a>
        <a href="courses">Courses</a>
        <a href="exams">Examinations</a>
        <a href="fee-structures">Fee Structures</a>
        <a href="student-fees">Student Fees</a>
        <a href="companies" class="active">Companies</a>
        <a href="jobs">Jobs</a>
        <a href="placement-drives">Placement Drives</a>
        <a href="applications">Applications</a>
    </nav>
</aside>

<main class="main">

    <div class="topbar">
        <div>
            <h1>Company Management</h1>
            <p>Register and manage recruiters for campus placements.</p>
        </div>
        <div class="admin">ADMIN PANEL</div>
    </div>

    <section class="stats">
        <div class="stat">
            <div class="stat-icon">🏢</div>
            <div class="stat-label">Registered Companies</div>
            <div class="stat-value"><%= totalCompanies %></div>
        </div>
        <div class="stat">
            <div class="stat-icon">📊</div>
            <div class="stat-label">Industries Represented</div>
            <div class="stat-value"><%= activeIndustries %></div>
        </div>
        <div class="stat">
            <div class="stat-icon">🌐</div>
            <div class="stat-label">Company Websites</div>
            <div class="stat-value">
                <%
                    int websiteCount = 0;
                    if (companies != null) {
                        for (Company c : companies) {
                            if (c.getWebsite() != null && !c.getWebsite().trim().isEmpty()) {
                                websiteCount++;
                            }
                        }
                    }
                %>
                <%= websiteCount %>
            </div>
        </div>
    </section>

    <section class="panel">
        <div class="panel-header">
            <div>
                <h2 id="formTitle">Register New Company</h2>
                <p>Add recruiter and company information.</p>
            </div>
        </div>

        <form id="companyForm" action="companies" method="post">
            <input type="hidden" name="action" id="action" value="add">
            <input type="hidden" name="companyId" id="companyId">
            <input type="hidden" name="userId" id="userId">

            <div class="form-grid">

                <div class="field">
                    <label>Company Name *</label>
                    <input type="text" name="companyName" id="companyName" required>
                </div>

                <div class="field">
                    <label>Recruiter Email *</label>
                    <input type="email" name="email" id="email" required>
                </div>

                <div class="field">
                    <label>Recruiter Password *</label>
                    <input type="password" name="password" id="password" minlength="8" required>
                    <div class="hint">Required during registration. Leave blank when updating.</div>
                </div>

                <div class="field">
                    <label>Industry</label>
                    <input type="text" name="industry" id="industry" placeholder="e.g. Information Technology">
                </div>

                <div class="field">
                    <label>Website</label>
                    <input type="url" name="website" id="website" placeholder="https://example.com">
                </div>

                <div class="field">
                    <label>Location</label>
                    <input type="text" name="location" id="location" placeholder="City, State">
                </div>

                <div class="field full">
                    <label>Company Description</label>
                    <textarea name="description" id="description" rows="4" placeholder="Enter company details..."></textarea>
                </div>

            </div>

            <div class="form-actions">
                <button type="submit" class="btn primary" id="saveButton">Register Company</button>
                <button type="button" class="btn secondary" onclick="resetForm()">Clear Form</button>
            </div>
        </form>
    </section>

    <section class="panel">
        <div class="panel-header">
            <div>
                <h2>Registered Companies</h2>
                <p>View and manage all registered recruiters.</p>
            </div>
        </div>

        <div class="toolbar">
            <input class="search" type="text" id="searchInput"
                   placeholder="Search company, email, industry...">
            <span class="hint">Total: <%= totalCompanies %> companies</span>
        </div>

        <div class="table-wrap">
            <table id="companyTable">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Company</th>
                        <th>Email</th>
                        <th>Industry</th>
                        <th>Website</th>
                        <th>Location</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>

                <%
                    if (companies != null && !companies.isEmpty()) {
                        for (Company company : companies) {
                %>
                    <tr>
                        <td><%= company.getCompanyId() %></td>
                        <td class="company-name"><%= company.getCompanyName() %></td>
                        <td class="email"><%= company.getEmail() %></td>
                        <td>
                            <span class="industry-tag">
                                <%= company.getIndustry() == null || company.getIndustry().trim().isEmpty()
                                    ? "Not specified" : company.getIndustry() %>
                            </span>
                        </td>
                        <td>
                            <% if (company.getWebsite() != null && !company.getWebsite().trim().isEmpty()) { %>
                                <a href="<%= company.getWebsite() %>" target="_blank" rel="noopener noreferrer">Visit</a>
                            <% } else { %>
                                -
                            <% } %>
                        </td>
                        <td><%= company.getLocation() == null ? "-" : company.getLocation() %></td>
                        <td>
                            <div class="actions">

                                <button type="button" class="btn edit"
                                    data-id="<%= company.getCompanyId() %>"
                                    data-userid="<%= company.getUserId() %>"
                                    data-name="<%= enc(company.getCompanyName()) %>"
                                    data-email="<%= enc(company.getEmail()) %>"
                                    data-industry="<%= enc(company.getIndustry()) %>"
                                    data-website="<%= enc(company.getWebsite()) %>"
                                    data-location="<%= enc(company.getLocation()) %>"
                                    data-description="<%= enc(company.getDescription()) %>"
                                    onclick="editCompany(this)">
                                    Edit
                                </button>

                                <form action="companies" method="post"
                                      onsubmit="return confirm('Delete this company?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="companyId"
                                           value="<%= company.getCompanyId() %>">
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
                        <td colspan="7" class="empty">No companies registered yet.</td>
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

function editCompany(button) {
    const d = button.dataset;

    document.getElementById("action").value = "update";
    document.getElementById("companyId").value = d.id;
    document.getElementById("userId").value = d.userid;
    document.getElementById("companyName").value = decodeValue(d.name);
    document.getElementById("email").value = decodeValue(d.email);
    document.getElementById("industry").value = decodeValue(d.industry);
    document.getElementById("website").value = decodeValue(d.website);
    document.getElementById("location").value = decodeValue(d.location);
    document.getElementById("description").value = decodeValue(d.description);

    document.getElementById("password").value = "";
    document.getElementById("password").required = false;

    document.getElementById("formTitle").innerText = "Update Company";
    document.getElementById("saveButton").innerText = "Update Company";

    window.scrollTo({top: 0, behavior: "smooth"});
}

function resetForm() {
    document.getElementById("companyForm").reset();
    document.getElementById("action").value = "add";
    document.getElementById("companyId").value = "";
    document.getElementById("userId").value = "";
    document.getElementById("password").required = true;

    document.getElementById("formTitle").innerText = "Register New Company";
    document.getElementById("saveButton").innerText = "Register Company";
}

document.getElementById("searchInput").addEventListener("input", function() {
    const query = this.value.toLowerCase();
    const rows = document.querySelectorAll("#companyTable tbody tr");

    rows.forEach(row => {
        row.style.display = row.innerText.toLowerCase().includes(query) ? "" : "none";
    });
});
</script>

</body>
</html>
