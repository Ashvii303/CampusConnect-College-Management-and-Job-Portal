
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.InterviewSchedule" %>
<%@ page import="com.college.model.Application" %>

<%!
    private String safe(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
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

    List<InterviewSchedule> interviews =
        (List<InterviewSchedule>) request.getAttribute("interviews");

    List<Application> eligibleApplications =
        (List<Application>) request.getAttribute("eligibleApplications");

    if (interviews == null) interviews = new java.util.ArrayList<>();
    if (eligibleApplications == null) eligibleApplications = new java.util.ArrayList<>();

    int total = interviews.size();
    int scheduled = 0;
    int completed = 0;
    int selected = 0;

    for (InterviewSchedule i : interviews) {
        if ("SCHEDULED".equals(i.getInterviewStatus())) scheduled++;
        if ("COMPLETED".equals(i.getInterviewStatus())) completed++;
        if ("SELECTED".equals(i.getInterviewResult())) selected++;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Interview Management | Campus+</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Arial, sans-serif;
    background: #f5f6fc;
    color: #292746;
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
}

.nav-link:hover,
.nav-link.active {
    background: rgba(255,255,255,.15);
    color: white;
}

.main {
    flex: 1;
    min-width: 0;
    padding: 32px 35px;
}

.topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 25px;
    gap: 15px;
}

.topbar h1 {
    font-size: 27px;
    color: #292746;
}

.topbar p {
    color: #88889d;
    font-size: 13px;
    margin-top: 6px;
}

.role-tag {
    background: #eeeaff;
    color: #5943a8;
    padding: 9px 15px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 700;
}

.back-link {
    display: inline-block;
    margin-bottom: 23px;
    color: #6650c8;
    text-decoration: none;
    font-size: 13px;
    font-weight: 600;
}

.stats {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 17px;
    margin-bottom: 25px;
}

.stat-card {
    background: white;
    padding: 21px;
    border-radius: 15px;
    border: 1px solid #eeedf5;
    box-shadow: 0 5px 20px rgba(40,35,90,.05);
}

.stat-icon {
    font-size: 23px;
    margin-bottom: 12px;
}

.stat-card p {
    color: #85869c;
    font-size: 13px;
    margin-bottom: 10px;
}

.stat-card h2 {
    color: #29264d;
    font-size: 27px;
}

.card {
    background: white;
    border-radius: 16px;
    padding: 25px;
    margin-bottom: 25px;
    border: 1px solid #eeedf5;
    box-shadow: 0 5px 20px rgba(40,35,90,.05);
}

.card-heading {
    margin-bottom: 22px;
}

.card-heading h2 {
    font-size: 19px;
    color: #29264d;
}

.card-heading p {
    color: #9292a5;
    font-size: 12px;
    margin-top: 6px;
}

.form-grid {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 17px;
}

.field {
    min-width: 0;
}

.field label,
.edit-form label {
    display: block;
    font-size: 12px;
    font-weight: 700;
    color: #55536e;
    margin-bottom: 7px;
}

input,
select,
textarea {
    width: 100%;
    padding: 11px 12px;
    border: 1px solid #e3e1ed;
    border-radius: 9px;
    background: #fff;
    color: #383650;
    font-family: inherit;
    font-size: 12px;
    outline: none;
}

input:focus,
select:focus,
textarea:focus {
    border-color: #7964d5;
    box-shadow: 0 0 0 3px rgba(121,100,213,.1);
}

textarea {
    resize: vertical;
    min-height: 75px;
}

.btn {
    padding: 11px 18px;
    border: none;
    border-radius: 9px;
    color: white;
    font-size: 12px;
    font-weight: 700;
    cursor: pointer;
    margin-top: 18px;
}

.add-btn {
    background: #6650c8;
}

.add-btn:hover {
    background: #4d3aa9;
}

.update-btn {
    background: #16845a;
    width: 100%;
}

.delete-btn {
    background: #dc4b59;
    margin-top: 8px;
}

.table-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 20px;
}

.search {
    width: 260px;
    max-width: 100%;
}

.table-wrapper {
    overflow-x: auto;
}

table {
    width: 100%;
    min-width: 1500px;
    border-collapse: collapse;
}

th {
    background: #f7f6fc;
    color: #77758e;
    text-transform: uppercase;
    font-size: 10px;
    letter-spacing: .6px;
    padding: 14px 12px;
    text-align: left;
    white-space: nowrap;
}

td {
    padding: 15px 12px;
    border-bottom: 1px solid #f0eff5;
    color: #48465e;
    font-size: 12px;
    vertical-align: top;
}

tbody tr:hover {
    background: #faf9ff;
}

.student-name {
    font-weight: 700;
    color: #302b59;
}

.sub-text {
    font-size: 11px;
    color: #9292a5;
    margin-top: 5px;
}

.edit-form {
    min-width: 220px;
    display: flex;
    flex-direction: column;
    gap: 7px;
}

.edit-form input,
.edit-form select,
.edit-form textarea {
    margin-bottom: 5px;
}

.status {
    display: inline-block;
    padding: 6px 10px;
    border-radius: 20px;
    font-size: 10px;
    font-weight: 800;
}

.SCHEDULED {
    background: #e9efff;
    color: #4164c8;
}

.COMPLETED {
    background: #e0f7eb;
    color: #208454;
}

.CANCELLED {
    background: #ffe8e9;
    color: #c34450;
}

.pending {
    background: #fff3d9;
    color: #a66b0b;
}

.selected {
    background: #e0f7eb;
    color: #208454;
}

.rejected {
    background: #ffe8e9;
    color: #c34450;
}

.next-round {
    background: #e9efff;
    color: #4164c8;
}

.result {
    display: inline-block;
    padding: 6px 10px;
    border-radius: 20px;
    font-size: 10px;
    font-weight: 800;
}

.empty {
    text-align: center;
    padding: 40px;
    color: #9292a5;
}

@media(max-width: 1100px) {
    .stats {
        grid-template-columns: repeat(2, 1fr);
    }

    .form-grid {
        grid-template-columns: repeat(2, 1fr);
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

    .topbar h1 {
        font-size: 22px;
    }

    .stats {
        gap: 10px;
    }

    .stat-card {
        padding: 15px;
    }

    .form-grid {
        grid-template-columns: 1fr;
    }

    .card {
        padding: 16px;
    }

    .table-heading {
        align-items: flex-start;
        flex-direction: column;
    }

    .search {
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
    <a href="companies" class="nav-link">▣ Companies</a>
    <a href="jobs" class="nav-link">▤ Jobs</a>
    <a href="placement-drives" class="nav-link">◷ Placement Drives</a>
    <a href="applications" class="nav-link">▤ Applications</a>
    <a href="interview-schedules" class="nav-link active">▣ Interviews</a>

    <div class="nav-label">Account</div>
    <a href="logout" class="nav-link">↪ Logout</a>
</aside>

<main class="main">

    <div class="topbar">
        <div>
            <h1>Interview Management</h1>
            <p>Schedule interviews and track candidate performance.</p>
        </div>
        <span class="role-tag"><%= role.replace("_", " ") %></span>
    </div>

    <a href="dashboard.jsp" class="back-link">← Back to Dashboard</a>

    <section class="stats">

        <div class="stat-card">
            <div class="stat-icon">📋</div>
            <p>Total Interviews</p>
            <h2><%= total %></h2>
        </div>

        <div class="stat-card">
            <div class="stat-icon">📅</div>
            <p>Scheduled</p>
            <h2><%= scheduled %></h2>
        </div>

        <div class="stat-card">
            <div class="stat-icon">✓</div>
            <p>Completed</p>
            <h2><%= completed %></h2>
        </div>

        <div class="stat-card">
            <div class="stat-icon">🏆</div>
            <p>Selected</p>
            <h2><%= selected %></h2>
        </div>

    </section>

    <section class="card">

        <div class="card-heading">
            <h2>Schedule New Interview</h2>
            <p>Create an interview schedule for an eligible application.</p>
        </div>

        <form action="interview-schedules" method="post">

            <input type="hidden" name="action" value="add">

            <div class="form-grid">

                <div class="field">
                    <label>Select Eligible Application</label>
                    <select name="applicationId" required>
                        <option value="">Select Application</option>

                        <% for (Application app : eligibleApplications) { %>
                            <option value="<%= app.getApplicationId() %>">
                                <%= app.getApplicationId() %> -
                                <%= safe(app.getStudentName()) %> -
                                <%= safe(app.getJobTitle()) %>
                            </option>
                        <% } %>
                    </select>
                </div>

                <div class="field">
                    <label>Interview Round</label>
                    <input type="text" name="interviewRound"
                           placeholder="Technical Round" required>
                </div>

                <div class="field">
                    <label>Interview Date</label>
                    <input type="date" name="interviewDate" required>
                </div>

                <div class="field">
                    <label>Interview Time</label>
                    <input type="time" name="interviewTime" required>
                </div>

                <div class="field">
                    <label>Interview Mode</label>
                    <select name="interviewMode" required>
                        <option value="">Select Mode</option>
                        <option value="ONLINE">Online</option>
                        <option value="OFFLINE">Offline</option>
                    </select>
                </div>

                <div class="field">
                    <label>Venue / Meeting Link</label>
                    <input type="text" name="venueOrLink"
                           placeholder="Enter venue or meeting link">
                </div>

                <div class="field">
                    <label>Interviewer Name</label>
                    <input type="text" name="interviewerName"
                           placeholder="Enter interviewer name">
                </div>

                <div class="field">
                    <label>Interview Status</label>
                    <select name="interviewStatus" required>
                        <option value="SCHEDULED">Scheduled</option>
                        <option value="COMPLETED">Completed</option>
                        <option value="CANCELLED">Cancelled</option>
                    </select>
                </div>

                <div class="field">
                    <label>Interview Result</label>
                    <select name="interviewResult" required>
                        <option value="PENDING">Pending</option>
                        <option value="SELECTED">Selected</option>
                        <option value="REJECTED">Rejected</option>
                        <option value="NEXT_ROUND">Next Round</option>
                    </select>
                </div>

                <div class="field">
                    <label>Interviewer Feedback</label>
                    <textarea name="feedback"
                              placeholder="Enter interview feedback"></textarea>
                </div>

                <div class="field">
                    <label>Remarks</label>
                    <textarea name="remarks"
                              placeholder="Additional information"></textarea>
                </div>

            </div>

            <button type="submit" class="btn add-btn">
                + Schedule Interview
            </button>

        </form>
    </section>

    <section class="card">

        <div class="table-heading">
            <div class="card-heading" style="margin:0;">
                <h2>Interview Schedules and Results</h2>
                <p>Manage interview details and update candidate results.</p>
            </div>

            <input type="text" id="searchInput"
                   class="search"
                   placeholder="Search interviews..."
                   onkeyup="searchInterviews()">
        </div>

        <div class="table-wrapper">
            <table id="interviewTable">

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Student</th>
                        <th>Company / Job</th>
                        <th>Round</th>
                        <th>Date / Time</th>
                        <th>Mode</th>
                        <th>Venue / Link</th>
                        <th>Interviewer</th>
                        <th>Interview Status</th>
                        <th>Interview Result</th>
                        <th>Feedback</th>
                        <th>Update Details</th>
                        <th>Delete</th>
                    </tr>
                </thead>

                <tbody>

                <% if (interviews.isEmpty()) { %>
                    <tr>
                        <td colspan="13" class="empty">
                            No interview schedules found.
                        </td>
                    </tr>
                <% } %>

                <% for (InterviewSchedule interview : interviews) {

                    String currentResult = interview.getInterviewResult();
                    if (currentResult == null) currentResult = "PENDING";

                    String currentStatus = interview.getInterviewStatus();
                    if (currentStatus == null) currentStatus = "SCHEDULED";

                    String currentMode = interview.getInterviewMode();
                    if (currentMode == null) currentMode = "ONLINE";

                    String currentTime = "";
                    if (interview.getInterviewTime() != null) {
                        String timeValue = interview.getInterviewTime().toString();
                        currentTime = timeValue.substring(0, Math.min(5, timeValue.length()));
                    }
                %>

                    <tr>

                        <td><%= interview.getInterviewId() %></td>

                        <td>
                            <div class="student-name">
                                <%= safe(interview.getStudentName()) %>
                            </div>
                            <div class="sub-text">
                                <%= safe(interview.getEnrollmentNumber()) %>
                            </div>
                        </td>

                        <td>
                            <div class="student-name">
                                <%= safe(interview.getCompanyName()) %>
                            </div>
                            <div class="sub-text">
                                <%= safe(interview.getJobTitle()) %>
                            </div>
                        </td>

                        <td><%= safe(interview.getInterviewRound()) %></td>

                        <td>
                            <%= interview.getInterviewDate() %>
                            <div class="sub-text"><%= currentTime %></div>
                        </td>

                        <td><%= safe(currentMode) %></td>

                        <td><%= safe(interview.getVenueOrLink()) %></td>

                        <td><%= safe(interview.getInterviewerName()) %></td>

                        <td>
                            <span class="status <%= safe(currentStatus) %>">
                                <%= safe(currentStatus) %>
                            </span>
                        </td>

                        <td>
                            <span class="result <%= 
                                "SELECTED".equals(currentResult) ? "selected" :
                                "REJECTED".equals(currentResult) ? "rejected" :
                                "NEXT_ROUND".equals(currentResult) ? "next-round" :
                                "pending" %>">
                                <%= safe(currentResult.replace("_", " ")) %>
                            </span>
                        </td>

                        <td><%= safe(interview.getFeedback()) %></td>

                        <td>

                            <form action="interview-schedules"
                                  method="post"
                                  class="edit-form">

                                <input type="hidden" name="action" value="update">

                                <input type="hidden" name="interviewId"
                                       value="<%= interview.getInterviewId() %>">

                                <input type="hidden" name="applicationId"
                                       value="<%= interview.getApplicationId() %>">

                                <label>Round</label>
                                <input type="text" name="interviewRound"
                                       value="<%= safe(interview.getInterviewRound()) %>"
                                       required>

                                <label>Date</label>
                                <input type="date" name="interviewDate"
                                       value="<%= interview.getInterviewDate() %>"
                                       required>

                                <label>Time</label>
                                <input type="time" name="interviewTime"
                                       value="<%= currentTime %>" required>

                                <label>Mode</label>
                                <select name="interviewMode" required>
                                    <option value="ONLINE"
                                        <%= "ONLINE".equals(currentMode) ? "selected" : "" %>>
                                        Online
                                    </option>
                                    <option value="OFFLINE"
                                        <%= "OFFLINE".equals(currentMode) ? "selected" : "" %>>
                                        Offline
                                    </option>
                                </select>

                                <label>Venue / Link</label>
                                <input type="text" name="venueOrLink"
                                       value="<%= safe(interview.getVenueOrLink()) %>">

                                <label>Interviewer</label>
                                <input type="text" name="interviewerName"
                                       value="<%= safe(interview.getInterviewerName()) %>">

                                <label>Interview Status</label>
                                <select name="interviewStatus" required>
                                    <option value="SCHEDULED"
                                        <%= "SCHEDULED".equals(currentStatus) ? "selected" : "" %>>
                                        Scheduled
                                    </option>
                                    <option value="COMPLETED"
                                        <%= "COMPLETED".equals(currentStatus) ? "selected" : "" %>>
                                        Completed
                                    </option>
                                    <option value="CANCELLED"
                                        <%= "CANCELLED".equals(currentStatus) ? "selected" : "" %>>
                                        Cancelled
                                    </option>
                                </select>

                                <label>Interview Result</label>
                                <select name="interviewResult" required>
                                    <option value="PENDING"
                                        <%= "PENDING".equals(currentResult) ? "selected" : "" %>>
                                        Pending
                                    </option>
                                    <option value="SELECTED"
                                        <%= "SELECTED".equals(currentResult) ? "selected" : "" %>>
                                        Selected
                                    </option>
                                    <option value="REJECTED"
                                        <%= "REJECTED".equals(currentResult) ? "selected" : "" %>>
                                        Rejected
                                    </option>
                                    <option value="NEXT_ROUND"
                                        <%= "NEXT_ROUND".equals(currentResult) ? "selected" : "" %>>
                                        Next Round
                                    </option>
                                </select>

                                <label>Interviewer Feedback</label>
                                <textarea name="feedback"
                                          placeholder="Enter feedback"><%= safe(interview.getFeedback()) %></textarea>

                                <label>Remarks</label>
                                <textarea name="remarks"
                                          placeholder="Remarks"><%= safe(interview.getRemarks()) %></textarea>

                                <button type="submit" class="btn update-btn">
                                    Update Interview
                                </button>

                            </form>

                        </td>

                        <td>
                            <form action="interview-schedules"
                                  method="post"
                                  onsubmit="return confirm('Delete this interview schedule?');">

                                <input type="hidden" name="action" value="delete">

                                <input type="hidden" name="interviewId"
                                       value="<%= interview.getInterviewId() %>">

                                <button type="submit" class="btn delete-btn">
                                    Delete
                                </button>
                            </form>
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
function searchInterviews() {
    const filter = document.getElementById("searchInput").value.toLowerCase();
    const rows = document.querySelectorAll("#interviewTable tbody tr");

    rows.forEach(function(row) {
        row.style.display =
            row.innerText.toLowerCase().includes(filter) ? "" : "none";
    });
}
</script>

</body>
</html>
