
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Course" %>
<%@ page import="com.college.model.Student" %>
<%@ page import="com.college.model.Attendance" %>
<%@ page import="com.college.model.User" %>

<%
    User loggedUser = (User) session.getAttribute("user");

    if (loggedUser == null ||
        !"FACULTY".equals(loggedUser.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Course> courses =
        (List<Course>) request.getAttribute("courses");

    List<Student> students =
        (List<Student>) request.getAttribute("students");

    List<Attendance> records =
        (List<Attendance>) request.getAttribute("records");

    Integer selectedCourseId =
        (Integer) request.getAttribute("selectedCourseId");

    String statusMessage = request.getParameter("status");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Faculty Attendance</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 25px;
            font-family: Arial, sans-serif;
            background: #f4f6fb;
            color: #263247;
        }

        .container {
            max-width: 1150px;
            margin: auto;
        }

        h2, h3 {
            color: #263b63;
        }

        .card {
            background: white;
            padding: 22px;
            margin-bottom: 22px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.07);
        }

        select, input, button {
            padding: 10px;
            margin: 6px 4px;
            border: 1px solid #ccd3df;
            border-radius: 5px;
        }

        button {
            background: #263b63;
            color: white;
            cursor: pointer;
            border: none;
        }

        button:hover {
            background: #172747;
        }

        .delete-btn {
            background: #c0392b;
        }

        .table-wrapper {
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }

        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #e2e6ed;
        }

        th {
            background: #263b63;
            color: white;
        }

        .message {
            padding: 12px;
            margin-bottom: 15px;
            border-radius: 5px;
            background: #edf3ff;
        }

        .inline-form {
            display: inline-block;
        }
    </style>
</head>

<body>

<div class="container">

    <h2>Faculty Attendance Management</h2>

    <p>
        Welcome, <strong><%= loggedUser.getFullName() %></strong>
    </p>

    <% if ("success".equals(statusMessage)) { %>
        <div class="message">Attendance operation completed.</div>
    <% } else if ("error".equals(statusMessage)) { %>
        <div class="message">
            Operation failed. Check the attendance details and try again.
        </div>
    <% } %>

    <div class="card">
        <h3>Select Assigned Course</h3>

        <% if (courses == null || courses.isEmpty()) { %>

            <p>No courses have been assigned to you yet.</p>

        <% } else { %>

            <form action="attendance" method="get">

                <select name="courseId" required>
                    <% for (Course course : courses) { %>

                        <option value="<%= course.getCourseId() %>"
                            <%= selectedCourseId != null &&
                                selectedCourseId == course.getCourseId()
                                ? "selected" : "" %>>

                            <%= course.getCourseName() %>
                            (<%= course.getCourseCode() %>)

                        </option>

                    <% } %>
                </select>

                <button type="submit">View Students</button>

            </form>

        <% } %>
    </div>

    <% if (selectedCourseId != null) { %>

        <div class="card">

            <h3>Mark Student Attendance</h3>

            <% if (students == null || students.isEmpty()) { %>

                <p>No eligible students found for this course.</p>

            <% } else { %>

                <form action="attendance" method="post">

                    <input type="hidden" name="action" value="add">

                    <input type="hidden"
                           name="courseId"
                           value="<%= selectedCourseId %>">

                    <label>Student:</label>

                    <select name="studentId" required>

                        <option value="">Select Student</option>

                        <% for (Student student : students) { %>

                            <option value="<%= student.getStudentId() %>">
                                <%= student.getFullName() %>
                                - <%= student.getEnrollmentNumber() %>
                            </option>

                        <% } %>

                    </select>

                    <br>

                    <label>Attendance Date:</label>

                    <input type="date"
                           name="attendanceDate"
                           required>

                    <label>Status:</label>

                    <select name="attendanceStatus" required>
                        <option value="PRESENT">Present</option>
                        <option value="ABSENT">Absent</option>
                    </select>

                    <br>

                    <label>Remarks:</label>

                    <input type="text"
                           name="remarks"
                           placeholder="Optional remarks">

                    <button type="submit">Save Attendance</button>

                </form>

            <% } %>

        </div>

        <div class="card">

            <h3>Attendance Records</h3>

            <div class="table-wrapper">

                <table>

                    <tr>
                        <th>Student</th>
                        <th>Enrollment No.</th>
                        <th>Course</th>
                        <th>Date</th>
                        <th>Status</th>
                        <th>Remarks</th>
                        <th>Actions</th>
                    </tr>

                    <%
                        boolean found = false;

                        if (records != null) {
                            for (Attendance record : records) {

                                if (record.getCourseId() ==
                                    selectedCourseId.intValue()) {

                                    found = true;
                    %>

                    <tr>

                        <td><%= record.getStudentName() %></td>

                        <td><%= record.getEnrollmentNumber() %></td>

                        <td><%= record.getCourseName() %></td>

                        <td><%= record.getAttendanceDate() %></td>

                        <td>

                            <form action="attendance"
                                  method="post"
                                  class="inline-form">

                                <input type="hidden"
                                       name="action"
                                       value="update">

                                <input type="hidden"
                                       name="courseId"
                                       value="<%= selectedCourseId %>">

                                <input type="hidden"
                                       name="attendanceId"
                                       value="<%= record.getAttendanceId() %>">

                                <select name="attendanceStatus">

                                    <option value="PRESENT"
                                        <%= "PRESENT".equals(
                                            record.getAttendanceStatus())
                                            ? "selected" : "" %>>
                                        Present
                                    </option>

                                    <option value="ABSENT"
                                        <%= "ABSENT".equals(
                                            record.getAttendanceStatus())
                                            ? "selected" : "" %>>
                                        Absent
                                    </option>

                                </select>

                        </td>

                        <td>

                                <input type="text"
                                       name="remarks"
                                       value="<%= record.getRemarks() == null
                                           ? "" : record.getRemarks() %>"
                                       placeholder="Remarks">

                        </td>

                        <td>

                                <button type="submit">Update</button>

                            </form>

                            <form action="attendance"
                                  method="post"
                                  class="inline-form"
                                  onsubmit="return confirm(
                                      'Delete this attendance record?');">

                                <input type="hidden"
                                       name="action"
                                       value="delete">

                                <input type="hidden"
                                       name="courseId"
                                       value="<%= selectedCourseId %>">

                                <input type="hidden"
                                       name="attendanceId"
                                       value="<%= record.getAttendanceId() %>">

                                <button type="submit"
                                        class="delete-btn">
                                    Delete
                                </button>

                            </form>

                        </td>

                    </tr>

                    <%
                                }
                            }
                        }

                        if (!found) {
                    %>

                    <tr>
                        <td colspan="7">
                            No attendance records found for this course.
                        </td>
                    </tr>

                    <% } %>

                </table>

            </div>

        </div>

    <% } %>

    <a href="faculty-dashboard.jsp">Back to Dashboard</a>

</div>

</body>
</html>
