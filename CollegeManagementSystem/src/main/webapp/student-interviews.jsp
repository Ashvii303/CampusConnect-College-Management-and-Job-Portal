
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.InterviewSchedule" %>

<%!
    public String safe(String value) {
        if (value == null || value.trim().isEmpty()) {
            return "-";
        }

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

    if (!"STUDENT".equals(role)) {
        response.sendError(403, "Access denied.");
        return;
    }

    List<InterviewSchedule> interviews =
        (List<InterviewSchedule>) request.getAttribute("interviews");

    if (interviews == null) {
        interviews = new java.util.ArrayList<>();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Interviews | College Portal</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #f4f6fb;
            color: #263238;
        }

        .header {
            background: #1e293b;
            color: white;
            padding: 22px 35px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .header h2 {
            margin: 0;
        }

        .header a {
            color: white;
            text-decoration: none;
            background: #475569;
            padding: 10px 16px;
            border-radius: 6px;
        }

        .container {
            max-width: 1200px;
            margin: 35px auto;
            padding: 0 20px;
        }

        .intro {
            margin-bottom: 25px;
        }

        .intro h2 {
            margin-bottom: 8px;
            color: #1e293b;
        }

        .card {
            background: white;
            padding: 22px;
            margin-bottom: 22px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.06);
        }

        .table-wrapper {
            overflow-x: auto;
        }

        table {
            width: 100%;
            min-width: 1050px;
            border-collapse: collapse;
        }

        th, td {
            padding: 13px;
            border-bottom: 1px solid #e5e7eb;
            text-align: left;
            vertical-align: top;
        }

        th {
            background: #eef2ff;
            color: #1e293b;
        }

        .status {
            display: inline-block;
            padding: 6px 10px;
            border-radius: 15px;
            font-size: 12px;
            font-weight: bold;
        }

        .pending {
            background: #fff3cd;
            color: #856404;
        }

        .selected {
            background: #d1fae5;
            color: #065f46;
        }

        .rejected {
            background: #fee2e2;
            color: #991b1b;
        }

        .next {
            background: #dbeafe;
            color: #1e40af;
        }

        .empty {
            text-align: center;
            padding: 35px;
            color: #64748b;
        }

        .back {
            display: inline-block;
            margin-top: 20px;
            text-decoration: none;
            color: #2563eb;
        }

        @media(max-width: 600px) {
            .header {
                padding: 18px;
            }

            .container {
                margin: 20px auto;
            }
        }
    </style>
</head>

<body>

<div class="header">
    <h2>College Management Portal</h2>
    <a href="logout">Logout</a>
</div>

<div class="container">

    <div class="intro">
        <h2>My Interview Details</h2>
        <p>View your interview schedules, results and interviewer feedback.</p>
    </div>

    <div class="card">

        <h3>Interview Schedule & Results</h3>

        <% if (interviews.isEmpty()) { %>

            <div class="empty">
                <h3>No Interviews Scheduled</h3>
                <p>Your interview details will appear here when the Placement Officer schedules an interview.</p>
            </div>

        <% } else { %>

            <div class="table-wrapper">

                <table>
                    <thead>
                        <tr>
                            <th>Company</th>
                            <th>Job Role</th>
                            <th>Interview Round</th>
                            <th>Date</th>
                            <th>Time</th>
                            <th>Mode</th>
                            <th>Venue / Link</th>
                            <th>Interviewer</th>
                            <th>Interview Status</th>
                            <th>Result</th>
                            <th>Feedback</th>
                        </tr>
                    </thead>

                    <tbody>

                    <% for (InterviewSchedule interview : interviews) { %>

                        <%
                            String result = interview.getInterviewResult();

                            String resultClass = "pending";

                            if ("SELECTED".equals(result)) {
                                resultClass = "selected";
                            } else if ("REJECTED".equals(result)) {
                                resultClass = "rejected";
                            } else if ("NEXT_ROUND".equals(result)) {
                                resultClass = "next";
                            }
                        %>

                        <tr>
                            <td><%= safe(interview.getCompanyName()) %></td>

                            <td><%= safe(interview.getJobTitle()) %></td>

                            <td><%= safe(interview.getInterviewRound()) %></td>

                            <td><%= interview.getInterviewDate() == null
                                    ? "-" : interview.getInterviewDate() %></td>

                            <td><%= interview.getInterviewTime() == null
                                    ? "-" : interview.getInterviewTime() %></td>

                            <td><%= safe(interview.getInterviewMode()) %></td>

                            <td><%= safe(interview.getVenueOrLink()) %></td>

                            <td><%= safe(interview.getInterviewerName()) %></td>

                            <td><%= safe(interview.getInterviewStatus()) %></td>

                            <td>
                                <span class="status <%= resultClass %>">
                                    <%= safe(result) %>
                                </span>
                            </td>

                            <td><%= safe(interview.getFeedback()) %></td>
                        </tr>

                    <% } %>

                    </tbody>
                </table>

            </div>

        <% } %>

    </div>

    <a class="back" href="dashboard.jsp">← Back to Dashboard</a>

</div>

</body>
</html>
