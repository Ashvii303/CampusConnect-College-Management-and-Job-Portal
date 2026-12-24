
package com.college.controller;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.college.dao.CourseDAO;
import com.college.dao.DepartmentDAO;
import com.college.model.Course;
import com.college.model.Department;
import com.college.model.User;

@WebServlet("/courses")
public class CourseServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private CourseDAO courseDAO;
    private DepartmentDAO departmentDAO;

    @Override
    public void init() {
        courseDAO = new CourseDAO();
        departmentDAO = new DepartmentDAO();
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

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        User user = getLoggedInUser(request);

        if (user == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        // ADMIN: View and manage all courses
        if ("ADMIN".equals(user.getRole())) {

            List<Course> courses = courseDAO.getAllCourses();
            List<Department> departments =
                    departmentDAO.getAllDepartments();

            request.setAttribute("courses", courses);
            request.setAttribute("departments", departments);

            request.getRequestDispatcher("courses.jsp")
                    .forward(request, response);

            return;
        }

        // FACULTY: View only assigned courses
        if ("FACULTY".equals(user.getRole())) {

            List<Course> courses =
                    courseDAO.getCoursesByFacultyUserId(user.getUserId());

            request.setAttribute("courses", courses);

            request.getRequestDispatcher("faculty-courses.jsp")
                    .forward(request, response);

            return;
        }

        response.sendError(HttpServletResponse.SC_FORBIDDEN,
                "Access denied");
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        User user = getLoggedInUser(request);

        if (user == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        // Only ADMIN can add, update or delete courses
        if (!"ADMIN".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Only administrators can manage courses");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        boolean success = false;

        try {

            if ("add".equals(action)) {

                Course course = readCourse(request);
                success = courseDAO.addCourse(course);

            } else if ("update".equals(action)) {

                Course course = readCourse(request);

                course.setCourseId(
                        Integer.parseInt(
                                request.getParameter("courseId")));

                success = courseDAO.updateCourse(course);

            } else if ("delete".equals(action)) {

                int courseId = Integer.parseInt(
                        request.getParameter("courseId"));

                success = courseDAO.deleteCourse(courseId);
            }

        } catch (Exception e) {
            e.printStackTrace();
            success = false;
        }

        response.sendRedirect("courses?status="
                + (success ? "success" : "error"));
    }

    private Course readCourse(HttpServletRequest request) {

        Course course = new Course();

        course.setCourseName(request.getParameter("courseName"));
        course.setCourseCode(request.getParameter("courseCode"));

        course.setDepartmentId(
                Integer.parseInt(request.getParameter("departmentId")));

        course.setSemester(
                Integer.parseInt(request.getParameter("semester")));

        course.setCredits(
                Integer.parseInt(request.getParameter("credits")));

        course.setDescription(request.getParameter("description"));

        return course;
    }
}
