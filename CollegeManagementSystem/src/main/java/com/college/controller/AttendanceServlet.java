
package com.college.controller;

import java.io.IOException;
import java.sql.Date;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.college.dao.AttendanceDAO;
import com.college.dao.CourseDAO;
import com.college.dao.StudentDAO;
import com.college.model.Attendance;
import com.college.model.Course;
import com.college.model.Student;
import com.college.model.User;

@WebServlet("/attendance")
public class AttendanceServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private AttendanceDAO attendanceDAO;
    private StudentDAO studentDAO;
    private CourseDAO courseDAO;

    @Override
    public void init() {
        attendanceDAO = new AttendanceDAO();
        studentDAO = new StudentDAO();
        courseDAO = new CourseDAO();
    }

    private User getLoggedInUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return null;
        }

        Object obj = session.getAttribute("user");

        if (obj instanceof User) {
            return (User) obj;
        }

        return null;
    }

    private int parseInt(String value) {
        return Integer.parseInt(value);
    }

    private boolean isValidStatus(String status) {
        return "PRESENT".equals(status) || "ABSENT".equals(status);
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        User user = getLoggedInUser(request);

        if (user == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        // STUDENT: View own attendance
        if ("STUDENT".equals(user.getRole())) {

            List<Attendance> records =
                    attendanceDAO.getAttendanceByUserId(user.getUserId());

            request.setAttribute("records", records);

            request.getRequestDispatcher("student-attendance.jsp")
                    .forward(request, response);

            return;
        }

        // ADMIN: Manage all attendance
        if ("ADMIN".equals(user.getRole())) {

            List<Attendance> records = attendanceDAO.getAllAttendance();
            List<Student> students = studentDAO.getAllStudents();
            List<Course> courses = courseDAO.getAllCourses();

            request.setAttribute("records", records);
            request.setAttribute("students", students);
            request.setAttribute("courses", courses);

            request.getRequestDispatcher("attendance.jsp")
                    .forward(request, response);

            return;
        }

        // FACULTY: Manage attendance only for assigned courses
        if ("FACULTY".equals(user.getRole())) {

            List<Course> courses =
                    courseDAO.getCoursesByFacultyUserId(user.getUserId());

            request.setAttribute("courses", courses);

            if (courses.isEmpty()) {
                request.setAttribute("records", List.of());
                request.setAttribute("students", List.of());
                request.getRequestDispatcher("faculty-attendance.jsp")
                        .forward(request, response);
                return;
            }

            int selectedCourseId = courses.get(0).getCourseId();

            String courseParameter =
                    request.getParameter("courseId");

            if (courseParameter != null && !courseParameter.isBlank()) {
                try {
                    int requestedCourseId = parseInt(courseParameter);

                    if (attendanceDAO.isCourseAssignedToFaculty(
                            user.getUserId(), requestedCourseId)) {
                        selectedCourseId = requestedCourseId;
                    }

                } catch (NumberFormatException e) {
                    // Keep the first assigned course selected.
                }
            }

            List<Student> students =
                    studentDAO.getStudentsByFacultyCourse(
                            user.getUserId(), selectedCourseId);

            List<Attendance> records =
                    attendanceDAO.getAttendanceByFacultyUserId(
                            user.getUserId());

            request.setAttribute("students", students);
            request.setAttribute("records", records);
            request.setAttribute("selectedCourseId", selectedCourseId);

            request.getRequestDispatcher("faculty-attendance.jsp")
                    .forward(request, response);

            return;
        }

        response.sendError(HttpServletResponse.SC_FORBIDDEN);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        User user = getLoggedInUser(request);

        if (user == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");
        boolean success = false;

        try {

            // ADMIN OPERATIONS
            if ("ADMIN".equals(user.getRole())) {

                if ("add".equals(action)) {

                    Attendance attendance = readAttendance(request);
                    success = attendanceDAO.addAttendance(attendance);

                } else if ("update".equals(action)) {

                    Attendance attendance = readAttendance(request);

                    attendance.setAttendanceId(
                            parseInt(request.getParameter("attendanceId")));

                    success = attendanceDAO.updateAttendance(attendance);

                } else if ("delete".equals(action)) {

                    int attendanceId =
                            parseInt(request.getParameter("attendanceId"));

                    success = attendanceDAO.deleteAttendance(attendanceId);
                }

                response.sendRedirect(
                        "attendance?status=" + (success ? "success" : "error"));
                return;
            }

            // FACULTY OPERATIONS
            if ("FACULTY".equals(user.getRole())) {

                int courseId =
                        parseInt(request.getParameter("courseId"));

                // Verify course assignment before every operation
                if (!attendanceDAO.isCourseAssignedToFaculty(
                        user.getUserId(), courseId)) {

                    response.sendError(HttpServletResponse.SC_FORBIDDEN);
                    return;
                }

                if ("add".equals(action)) {

                    String status =
                            request.getParameter("attendanceStatus");

                    if (!isValidStatus(status)) {
                        throw new IllegalArgumentException(
                                "Invalid attendance status");
                    }

                    Attendance attendance = new Attendance();

                    attendance.setStudentId(
                            parseInt(request.getParameter("studentId")));

                    attendance.setCourseId(courseId);

                    attendance.setAttendanceDate(
                            Date.valueOf(
                                    request.getParameter("attendanceDate")));

                    attendance.setAttendanceStatus(status);

                    attendance.setRemarks(
                            request.getParameter("remarks"));

                    success = attendanceDAO.addAttendanceByFaculty(
                            user.getUserId(), attendance);

                } else if ("update".equals(action)) {

                    String status =
                            request.getParameter("attendanceStatus");

                    if (!isValidStatus(status)) {
                        throw new IllegalArgumentException(
                                "Invalid attendance status");
                    }

                    Attendance attendance = new Attendance();

                    attendance.setAttendanceId(
                            parseInt(request.getParameter("attendanceId")));

                    attendance.setAttendanceStatus(status);

                    attendance.setRemarks(
                            request.getParameter("remarks"));

                    success = attendanceDAO.updateAttendanceByFaculty(
                            user.getUserId(), attendance);

                } else if ("delete".equals(action)) {

                    int attendanceId =
                            parseInt(request.getParameter("attendanceId"));

                    success = attendanceDAO.deleteAttendanceByFaculty(
                            user.getUserId(), attendanceId);
                }

                response.sendRedirect(
                        "attendance?courseId=" + courseId
                        + "&status=" + (success ? "success" : "error"));
                return;
            }

            response.sendError(HttpServletResponse.SC_FORBIDDEN);

        } catch (Exception e) {
            e.printStackTrace();

            String redirect = "attendance?status=error";

            if ("FACULTY".equals(user.getRole())) {
                String courseId = request.getParameter("courseId");

                if (courseId != null && courseId.matches("\\d+")) {
                    redirect = "attendance?courseId=" + courseId
                            + "&status=error";
                }
            }

            response.sendRedirect(redirect);
        }
    }

    private Attendance readAttendance(HttpServletRequest request) {

        Attendance attendance = new Attendance();

        attendance.setStudentId(
                parseInt(request.getParameter("studentId")));

        attendance.setCourseId(
                parseInt(request.getParameter("courseId")));

        attendance.setAttendanceDate(
                Date.valueOf(request.getParameter("attendanceDate")));

        String status = request.getParameter("attendanceStatus");

        if (!isValidStatus(status)) {
            throw new IllegalArgumentException(
                    "Invalid attendance status");
        }

        attendance.setAttendanceStatus(status);
        attendance.setRemarks(request.getParameter("remarks"));

        return attendance;
    }
}
