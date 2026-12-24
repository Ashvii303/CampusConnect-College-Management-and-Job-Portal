
<%@ page import="com.college.model.User" %>

<%
    User user = (User) session.getAttribute("user");

    if (user == null || !"FACULTY".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Faculty Dashboard</title>

    <style>
        * {
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            margin: 0;
            background: #f4f6fb;
            color: #263247;
        }

        .header {
            background: #263b80;
            color: white;
            padding: 22px 35px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }

        .header h2 {
            margin: 0 0 6px;
        }

        .logout {
            background: white;
            color: #263b80;
            padding: 11px 20px;
            border-radius: 7px;
            text-decoration: none;
            font-weight: bold;
        }

        .container {
            max-width: 1150px;
            margin: 35px auto;
            padding: 0 20px;
        }

        .welcome {
            margin-bottom: 30px;
        }

        .welcome h1 {
            margin-bottom: 8px;
        }

        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
            gap: 22px;
        }

        .card {
            display: block;
            background: white;
            padding: 25px;
            border-radius: 12px;
            text-decoration: none;
            color: #263247;
            box-shadow: 0 3px 12px rgba(0,0,0,0.06);
            transition: 0.2s;
        }

        .card:hover {
            transform: translateY(-4px);
        }

        .card h3 {
            color: #263b80;
            margin-top: 0;
        }

        .card p {
            color: #68748a;
            line-height: 1.5;
        }
    </style>
</head>

<body>

    <div class="header">
        <div>
            <h2>College Management System</h2>
            <p>Faculty Portal</p>
        </div>

        <a href="logout" class="logout">Logout</a>
    </div>

    <div class="container">

        <div class="welcome">
            <h1>Welcome, <%= user.getFullName() %>!</h1>
            <p>Manage your academic activities from your dashboard.</p>
        </div>

        <div class="grid">

            <a href="attendance" class="card">
                <h3>Manage Attendance</h3>
                <p>View and manage student attendance records.</p>
            </a>

            <a href="courses" class="card">
                <h3>My Courses</h3>
                <p>View available courses and course information.</p>
            </a>

            <a href="exam-results" class="card">
                <h3>Academic Results</h3>
                <p>View examination result records.</p>
            </a>

            <a href="faculty-profile" class="card">
                <h3>My Profile</h3>
                <p>View your personal and professional faculty information.</p>
            </a>

        </div>
    </div>

</body>
</html>
