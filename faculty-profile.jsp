
<%@ page import="com.college.model.Faculty" %>
<%@ page import="com.college.model.User" %>

<%
    User user = (User) session.getAttribute("user");

    if (user == null || !"FACULTY".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    Faculty faculty = (Faculty) request.getAttribute("faculty");

    if (faculty == null) {
        response.sendRedirect("faculty-profile");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Faculty Profile</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 30px;
            font-family: Arial, sans-serif;
            background: #f3f5fa;
            color: #263238;
        }

        .container {
            max-width: 850px;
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
            color: #243b64;
            margin: 0;
        }

        .back {
            background: #243b64;
            color: white;
            padding: 10px 16px;
            text-decoration: none;
            border-radius: 6px;
        }

        .profile-card {
            background: white;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.07);
        }

        .profile-header {
            text-align: center;
            margin-bottom: 30px;
        }

        .avatar {
            width: 85px;
            height: 85px;
            border-radius: 50%;
            background: #243b64;
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 32px;
            font-weight: bold;
            margin: 0 auto 15px;
        }

        .profile-header h3 {
            margin: 5px 0;
            color: #243b64;
        }

        .profile-header p {
            color: #777;
            margin: 5px 0;
        }

        .details {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }

        .detail {
            padding: 15px;
            background: #f7f8fc;
            border-radius: 8px;
        }

        .detail label {
            display: block;
            color: #777;
            font-size: 13px;
            margin-bottom: 8px;
        }

        .detail span {
            font-weight: bold;
            overflow-wrap: anywhere;
        }

        .note {
            margin-top: 25px;
            color: #777;
            font-size: 13px;
            text-align: center;
        }

        @media(max-width: 600px) {
            body {
                padding: 15px;
            }

            .details {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <div class="header">
        <h2>My Faculty Profile</h2>
        <a href="faculty-dashboard.jsp" class="back">
            Back to Dashboard
        </a>
    </div>

    <div class="profile-card">

        <div class="profile-header">

            <div class="avatar">
                <%= faculty.getFullName() != null
                    && !faculty.getFullName().isEmpty()
                    ? faculty.getFullName().substring(0, 1).toUpperCase()
                    : "F" %>
            </div>

            <h3><%= faculty.getFullName() %></h3>
            <p><%= faculty.getDesignation() == null
                    ? "Faculty Member" : faculty.getDesignation() %></p>

        </div>

        <div class="details">

            <div class="detail">
                <label>Full Name</label>
                <span><%= faculty.getFullName() %></span>
            </div>

            <div class="detail">
                <label>Email Address</label>
                <span><%= faculty.getEmail() %></span>
            </div>

            <div class="detail">
                <label>Employee ID</label>
                <span><%= faculty.getEmployeeId() %></span>
            </div>

            <div class="detail">
                <label>Department</label>
                <span><%= faculty.getDepartmentName() == null
                    ? "Not Assigned" : faculty.getDepartmentName() %></span>
            </div>

            <div class="detail">
                <label>Designation</label>
                <span><%= faculty.getDesignation() == null
                    ? "Not Specified" : faculty.getDesignation() %></span>
            </div>

            <div class="detail">
                <label>Phone Number</label>
                <span><%= faculty.getPhone() == null
                    ? "Not Available" : faculty.getPhone() %></span>
            </div>

        </div>

        <p class="note">Your faculty profile is currently view-only.</p>

    </div>

</div>

</body>
</html>
