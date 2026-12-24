
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.ExamResult" %>
<%@ page import="com.college.model.User" %>

<%
    User loggedInUser = (User) session.getAttribute("user");

    if (loggedInUser == null ||
        !"STUDENT".equalsIgnoreCase(loggedInUser.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<ExamResult> results =
        (List<ExamResult>) request.getAttribute("results");

    if (results == null) {
        results = new java.util.ArrayList<>();
    }

    double totalObtained = 0;
    double totalMaximum = 0;

    for (ExamResult result : results) {
        totalObtained += result.getObtainedMarks();
        totalMaximum += result.getTotalMarks();
    }

    double overallPercentage = totalMaximum == 0
        ? 0 : (totalObtained / totalMaximum) * 100;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Academic Results</title>

    <style>
        * {
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            margin: 0;
            padding: 30px;
            background: #f4f6fb;
            color: #263247;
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
            gap: 12px;
            margin-bottom: 25px;
        }

        h1 {
            margin: 0 0 8px;
        }

        .back {
            text-decoration: none;
            background: #263b80;
            color: white;
            padding: 11px 18px;
            border-radius: 7px;
        }

        .summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 18px;
            margin-bottom: 25px;
        }

        .card, .results-section {
            background: white;
            padding: 22px;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.06);
        }

        .card h3 {
            margin: 0 0 12px;
            color: #65718a;
            font-size: 15px;
        }

        .card p {
            margin: 0;
            font-size: 27px;
            font-weight: bold;
        }

        .results-section {
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 650px;
        }

        th, td {
            padding: 14px;
            text-align: left;
            border-bottom: 1px solid #e8ebf1;
        }

        th {
            background: #f0f3fa;
        }

        .empty {
            text-align: center;
            padding: 25px;
            color: #777;
        }

        .percentage {
            color: #16834a;
            font-weight: bold;
        }

        .remarks {
            color: #596579;
        }
    </style>
</head>

<body>
<div class="container">

    <div class="header">
        <div>
            <h1>My Academic Results</h1>
            <p>View your examination marks and performance.</p>
        </div>

        <a href="dashboard.jsp" class="back">Back to Dashboard</a>
    </div>

    <div class="summary">
        <div class="card">
            <h3>Total Examinations</h3>
            <p><%= results.size() %></p>
        </div>

        <div class="card">
            <h3>Total Marks Obtained</h3>
            <p><%= String.format("%.2f", totalObtained) %></p>
        </div>

        <div class="card">
            <h3>Maximum Marks</h3>
            <p><%= String.format("%.2f", totalMaximum) %></p>
        </div>

        <div class="card">
            <h3>Overall Percentage</h3>
            <p><%= String.format("%.2f", overallPercentage) %>%</p>
        </div>
    </div>

    <div class="results-section">
        <h2>Examination Records</h2>

        <table>
            <tr>
                <th>Exam Name</th>
                <th>Obtained Marks</th>
                <th>Total Marks</th>
                <th>Percentage</th>
                <th>Remarks</th>
            </tr>

            <% if (results.isEmpty()) { %>

                <tr>
                    <td colspan="5" class="empty">
                        No examination results available yet.
                    </td>
                </tr>

            <% } else {
                for (ExamResult result : results) {
                    double percentage = result.getTotalMarks() == 0
                        ? 0
                        : (result.getObtainedMarks()
                           / result.getTotalMarks()) * 100;
            %>

                <tr>
                    <td><%= result.getExamName() %></td>
                    <td><%= result.getObtainedMarks() %></td>
                    <td><%= result.getTotalMarks() %></td>
                    <td class="percentage">
                        <%= String.format("%.2f", percentage) %>%
                    </td>
                    <td class="remarks">
                        <%= result.getRemarks() == null ||
                            result.getRemarks().trim().isEmpty()
                            ? "-" : result.getRemarks() %>
                    </td>
                </tr>

            <%  }
               } %>
        </table>
    </div>

</div>
</body>
</html>
