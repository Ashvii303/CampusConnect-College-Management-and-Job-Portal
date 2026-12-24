
<%@ page import="com.college.model.Student" %>
<%@ page import="com.college.model.User" %>
<%
    User user = (User) session.getAttribute("user");

    if (user == null || !"STUDENT".equals(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    Student student = (Student) request.getAttribute("student");

    if (student == null) {
        response.sendRedirect("students");
        return;
    }

    String name = student.getFullName() == null ? "" : student.getFullName();
    String email = student.getEmail() == null ? "" : student.getEmail();
    String enrollment = student.getEnrollmentNumber() == null ? "" : student.getEnrollmentNumber();
    String department = student.getDepartmentName() == null ? "Not assigned" : student.getDepartmentName();
    String phone = student.getPhone() == null ? "Not provided" : student.getPhone();
    String dob = student.getDateOfBirth() == null ? "Not provided" : student.getDateOfBirth();

    String admissionYear = student.getAdmissionYear() == 0
            ? "Not available" : String.valueOf(student.getAdmissionYear());

    String cgpa = String.format("%.2f", student.getCgpa());
%>

<%!
    public String escapeHtml(String value) {
        if (value == null) return "";

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#x27;");
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Profile | College Portal</title>

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
        }

        body {
            background: #f4f6fb;
            color: #263247;
        }

        .navbar {
            background: #172554;
            color: white;
            padding: 20px 6%;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .navbar h2 {
            font-size: 21px;
        }

        .navbar a {
            color: white;
            text-decoration: none;
            background: #334b82;
            padding: 10px 17px;
            border-radius: 7px;
        }

        .container {
            max-width: 1050px;
            margin: 35px auto;
            padding: 0 20px;
        }

        .heading {
            margin-bottom: 25px;
        }

        .heading h1 {
            font-size: 28px;
            margin-bottom: 8px;
        }

        .heading p {
            color: #68758a;
        }

        .profile-card {
            background: white;
            border-radius: 14px;
            padding: 30px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.06);
        }

        .profile-header {
            display: flex;
            align-items: center;
            gap: 20px;
            padding-bottom: 25px;
            border-bottom: 1px solid #e8ebf1;
        }

        .avatar {
            width: 75px;
            height: 75px;
            border-radius: 50%;
            background: #dbeafe;
            color: #1d4ed8;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 30px;
            font-weight: bold;
        }

        .profile-header h2 {
            margin-bottom: 7px;
        }

        .profile-header p {
            color: #68758a;
        }

        .section-title {
            margin: 28px 0 18px;
            font-size: 19px;
            color: #172554;
        }

        .details-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 22px;
        }

        .detail {
            background: #f8fafc;
            padding: 17px;
            border-radius: 9px;
            border: 1px solid #edf0f5;
        }

        .detail label {
            display: block;
            color: #718096;
            font-size: 13px;
            margin-bottom: 8px;
        }

        .detail p {
            font-size: 16px;
            font-weight: 600;
            overflow-wrap: anywhere;
        }

        .cgpa {
            color: #15803d;
        }

        .note {
            margin-top: 25px;
            background: #eff6ff;
            color: #1e40af;
            padding: 14px;
            border-radius: 8px;
            font-size: 14px;
        }

        @media(max-width: 600px) {
            .details-grid {
                grid-template-columns: 1fr;
            }

            .profile-card {
                padding: 20px;
            }

            .navbar {
                padding: 17px 5%;
            }
        }
    </style>
</head>

<body>

    <div class="navbar">
        <h2>College Management Portal</h2>
        <a href="dashboard.jsp">Back to Dashboard</a>
    </div>

    <div class="container">

        <div class="heading">
            <h1>My Profile</h1>
            <p>View your personal and academic information.</p>
        </div>

        <div class="profile-card">

            <div class="profile-header">
                <div class="avatar">
                    <%= escapeHtml(name.isEmpty() ? "S" :
                        name.substring(0, 1).toUpperCase()) %>
                </div>

                <div>
                    <h2><%= escapeHtml(name) %></h2>
                    <p><%= escapeHtml(email) %></p>
                </div>
            </div>

            <h3 class="section-title">Personal Information</h3>

            <div class="details-grid">

                <div class="detail">
                    <label>Full Name</label>
                    <p><%= escapeHtml(name) %></p>
                </div>

                <div class="detail">
                    <label>Email Address</label>
                    <p><%= escapeHtml(email) %></p>
                </div>

                <div class="detail">
                    <label>Phone Number</label>
                    <p><%= escapeHtml(phone) %></p>
                </div>

                <div class="detail">
                    <label>Date of Birth</label>
                    <p><%= escapeHtml(dob) %></p>
                </div>

                <div class="detail">
                    <label>Enrollment Number</label>
                    <p><%= escapeHtml(enrollment) %></p>
                </div>

                <div class="detail">
                    <label>Department</label>
                    <p><%= escapeHtml(department) %></p>
                </div>

            </div>

            <h3 class="section-title">Academic Information</h3>

            <div class="details-grid">

                <div class="detail">
                    <label>Current Semester</label>
                    <p><%= student.getSemester() %></p>
                </div>

                <div class="detail">
                    <label>Admission Year</label>
                    <p><%= escapeHtml(admissionYear) %></p>
                </div>

                <div class="detail">
                    <label>Current CGPA</label>
                    <p class="cgpa"><%= escapeHtml(cgpa) %></p>
                </div>

            </div>

            <div class="note">
                Your profile information is managed by the college administrator.
                Contact the administrator if any information needs correction.
            </div>

        </div>
    </div>

</body>
</html>
