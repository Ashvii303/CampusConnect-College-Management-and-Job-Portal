
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Course" %>
<%@ page import="com.college.model.User" %>

<%
    User user = (User) session.getAttribute("user");

    if (user == null || !"FACULTY".equals(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Course> courses =
        (List<Course>) request.getAttribute("courses");
%>

<!DOCTYPE html>
<html>
<head>
    <title>My Courses</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f6f9;
            padding: 30px;
        }
        .container {
            max-width: 900px;
            margin: auto;
            background: white;
            padding: 25px;
            border-radius: 10px;
        }
        .course {
            padding: 18px;
            margin: 15px 0;
            background: #eef3ff;
            border-radius: 8px;
        }
        a {
            color: #2455b5;
            text-decoration: none;
        }
        .back {
            display: inline-block;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<div class="container">

    <a class="back" href="faculty-dashboard.jsp">← Back to Dashboard</a>

    <h2>My Assigned Courses</h2>

    <% if (courses == null || courses.isEmpty()) { %>

        <p>No courses have been assigned to you yet.</p>

    <% } else {
        for (Course course : courses) { %>

        <div class="course">
            <h3><%= course.getCourseName() %></h3>
            <p>
                Course Code: <%= course.getCourseCode() %>
            </p>
            <a href="attendance?courseId=<%= course.getCourseId() %>">
                Manage Attendance
            </a>
        </div>

    <%  }
       }
    %>

</div>

</body>
</html>
