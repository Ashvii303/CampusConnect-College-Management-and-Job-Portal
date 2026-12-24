
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.ExamResult" %>
<%@ page import="com.college.model.User" %>

<%
    User user = (User) session.getAttribute("user");

    if (user == null || !"FACULTY".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<ExamResult> results =
        (List<ExamResult>) request.getAttribute("results");

    if (results == null) {
        results = new java.util.ArrayList<>();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Academic Results | Faculty</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 30px;
            font-family: Arial, sans-serif;
            background: #f4f6fb;
            color: #263238;
        }

        .container {
            max-width: 1100px;
            margin: auto;
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 25px;
        }

        h2 {
            margin: 0;
            color: #243b64;
        }

        .back {
            background: #243b64;
            color: white;
            padding: 10px 16px;
            text-decoration: none;
            border-radius: 6px;
        }

        .card {
            background: white;
            padding: 22px;
            border-radius: 10px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.07);
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 750px;
        }

        th, td {
            padding: 13px;
            text-align: left;
            border-bottom: 1px solid #e5e7eb;
        }

        th {
            background: #edf1f8;
            color: #243b64;
        }

        .empty {
            text-align: center;
            padding: 30px;
            color: #777;
        }

        .readonly {
            margin-bottom: 18px;
            color: #687386;
            font-size: 14px;
        }
    </style>
</head>

<body>

<div class="container">

    <div class="header">
        <h2>Academic Results</h2>
        <a href="faculty-dashboard.jsp" class="back">Back to Dashboard</a>
    </div>

    <div class="card">

        <p class="readonly">
            You can view academic results for your assigned courses.
            This page is read-only.
        </p>

        <table>
            <thead>
                <tr>
                    <th>Student Name</th>
                    <th>Enrollment Number</th>
                    <th>Exam Name</th>
                    <th>Obtained Marks</th>
                    <th>Total Marks</th>
                    <th>Remarks</th>
                </tr>
            </thead>

            <tbody>

            <% if (results.isEmpty()) { %>

                <tr>
                    <td colspan="6" class="empty">
                        No academic results found for your assigned courses.
                    </td>
                </tr>

            <% } else {
                for (ExamResult result : results) { %>

                <tr>
                    <td><%= result.getStudentName() == null ? "" : result.getStudentName() %></td>
                    <td><%= result.getEnrollmentNumber() == null ? "" : result.getEnrollmentNumber() %></td>
                    <td><%= result.getExamName() == null ? "" : result.getExamName() %></td>
                    <td><%= result.getObtainedMarks() %></td>
                    <td><%= result.getTotalMarks() %></td>
                    <td><%= result.getRemarks() == null ? "" : result.getRemarks() %></td>
                </tr>

            <%  }
               } %>

            </tbody>
        </table>

    </div>

</div>

</body>
</html>
