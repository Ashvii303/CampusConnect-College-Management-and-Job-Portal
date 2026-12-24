
<%@ page import="java.util.*" %>
<%@ page import="com.college.model.Attendance" %>
<%@ page import="com.college.model.User" %>

<%
    User loggedInUser = (User) session.getAttribute("user");

    if (loggedInUser == null || !"STUDENT".equalsIgnoreCase(loggedInUser.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Attendance> records =
        (List<Attendance>) request.getAttribute("records");

    if (records == null) {
        records = new ArrayList<>();
    }

    Map<String, int[]> courseStats = new LinkedHashMap<>();

    int totalClasses = 0;
    int totalPresent = 0;
    int totalAbsent = 0;

    for (Attendance a : records) {
        String course = a.getCourseName();

        if (!courseStats.containsKey(course)) {
            courseStats.put(course, new int[]{0, 0});
        }

        int[] stats = courseStats.get(course);
        stats[0]++;

        totalClasses++;

        if ("PRESENT".equalsIgnoreCase(a.getAttendanceStatus())) {
            stats[1]++;
            totalPresent++;
        } else {
            totalAbsent++;
        }
    }

    double overallPercentage = totalClasses == 0
        ? 0 : (totalPresent * 100.0 / totalClasses);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Attendance</title>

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
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 18px;
            margin-bottom: 25px;
        }

        .card {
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

        .section {
            background: white;
            padding: 22px;
            border-radius: 12px;
            margin-bottom: 22px;
            overflow-x: auto;
            box-shadow: 0 3px 12px rgba(0,0,0,0.06);
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 550px;
        }

        th, td {
            padding: 13px;
            text-align: left;
            border-bottom: 1px solid #e8ebf1;
        }

        th {
            background: #f0f3fa;
        }

        .present {
            color: #16834a;
            font-weight: bold;
        }

        .absent {
            color: #d13c3c;
            font-weight: bold;
        }

        .empty {
            text-align: center;
            padding: 25px;
            color: #777;
        }
    </style>
</head>

<body>
<div class="container">

    <div class="header">
        <div>
            <h1>My Attendance</h1>
            <p>View your attendance records and subject-wise percentage.</p>
        </div>
        <a href="dashboard.jsp" class="back">Back to Dashboard</a>
    </div>

    <div class="summary">
        <div class="card">
            <h3>Total Classes</h3>
            <p><%= totalClasses %></p>
        </div>

        <div class="card">
            <h3>Present</h3>
            <p><%= totalPresent %></p>
        </div>

        <div class="card">
            <h3>Absent</h3>
            <p><%= totalAbsent %></p>
        </div>

        <div class="card">
            <h3>Overall Attendance</h3>
            <p><%= String.format("%.2f", overallPercentage) %>%</p>
        </div>
    </div>

    <div class="section">
        <h2>Subject-wise Attendance</h2>

        <table>
            <tr>
                <th>Subject</th>
                <th>Total Classes</th>
                <th>Present</th>
                <th>Percentage</th>
            </tr>

            <% if (courseStats.isEmpty()) { %>
                <tr>
                    <td colspan="4" class="empty">
                        No attendance records found.
                    </td>
                </tr>
            <% } else {
                for (Map.Entry<String, int[]> entry : courseStats.entrySet()) {
                    int[] stats = entry.getValue();
                    double percentage = stats[0] == 0
                        ? 0 : stats[1] * 100.0 / stats[0];
            %>
                <tr>
                    <td><%= entry.getKey() %></td>
                    <td><%= stats[0] %></td>
                    <td><%= stats[1] %></td>
                    <td><%= String.format("%.2f", percentage) %>%</td>
                </tr>
            <%  }
               } %>
        </table>
    </div>

    <div class="section">
        <h2>Attendance History</h2>

        <table>
            <tr>
                <th>Date</th>
                <th>Subject</th>
                <th>Status</th>
                <th>Remarks</th>
            </tr>

            <% if (records.isEmpty()) { %>
                <tr>
                    <td colspan="4" class="empty">
                        No attendance history available.
                    </td>
                </tr>
            <% } else {
                for (Attendance a : records) {
            %>
                <tr>
                    <td><%= a.getAttendanceDate() %></td>
                    <td><%= a.getCourseName() %></td>
                    <td class="<%= "PRESENT".equalsIgnoreCase(a.getAttendanceStatus()) ? "present" : "absent" %>">
                        <%= a.getAttendanceStatus() %>
                    </td>
                    <td><%= a.getRemarks() == null ? "-" : a.getRemarks() %></td>
                </tr>
            <%  }
               } %>
        </table>
    </div>

</div>
</body>
</html>
