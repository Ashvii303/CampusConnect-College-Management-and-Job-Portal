
package com.college.controller;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.college.dao.StudentDAO;
import com.college.dao.DepartmentDAO;
import com.college.model.Student;
import com.college.model.User;

@WebServlet("/students")
public class StudentServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private StudentDAO studentDAO;
    private DepartmentDAO departmentDAO;

    @Override
    public void init() {
        studentDAO = new StudentDAO();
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

    private boolean isAdmin(HttpServletRequest request) {
        User user = getLoggedInUser(request);

        return user != null && "ADMIN".equals(user.getRole());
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

        // STUDENT: Show only their own profile
        if ("STUDENT".equals(user.getRole())) {

            Student student =
                    studentDAO.getStudentByUserId(user.getUserId());

            if (student == null) {
                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND,
                        "Student profile not found."
                );
                return;
            }

            request.setAttribute("student", student);

            request.getRequestDispatcher(
                    "student-profile.jsp"
            ).forward(request, response);

            return;
        }

        // ADMIN: Show all student records
        if (isAdmin(request)) {

            request.setAttribute(
                    "students",
                    studentDAO.getAllStudents()
            );

            request.setAttribute(
                    "departments",
                    departmentDAO.getAllDepartments()
            );

            request.getRequestDispatcher(
                    "students.jsp"
            ).forward(request, response);

            return;
        }

        response.sendError(HttpServletResponse.SC_FORBIDDEN);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Only Admin can modify student records
        if (!isAdmin(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = request.getParameter("action");

        try {

            if ("add".equals(action)) {

                Student student = readStudent(request);

                String password = request.getParameter("password");

                if (password == null || password.length() < 8) {
                    response.sendRedirect(
                            "students?status=invalidpassword"
                    );
                    return;
                }

                boolean success =
                        studentDAO.addStudent(student, password);

                response.sendRedirect(
                        "students?status=" +
                        (success ? "success" : "error")
                );

            } else if ("update".equals(action)) {

                Student student = readStudent(request);

                student.setStudentId(Integer.parseInt(
                        request.getParameter("studentId")));

                student.setUserId(Integer.parseInt(
                        request.getParameter("userId")));

                boolean success =
                        studentDAO.updateStudent(student);

                response.sendRedirect(
                        "students?status=" +
                        (success ? "updated" : "error")
                );

            } else if ("delete".equals(action)) {

                int studentId = Integer.parseInt(
                        request.getParameter("studentId"));

                boolean success =
                        studentDAO.deleteStudent(studentId);

                response.sendRedirect(
                        "students?status=" +
                        (success ? "deleted" : "error")
                );

            } else {

                response.sendRedirect("students?status=error");
            }

        } catch (IllegalArgumentException e) {

            response.sendRedirect("students?status=invalidcgpa");

        } catch (Exception e) {

            e.printStackTrace();
            response.sendRedirect("students?status=error");
        }
    }

    private Student readStudent(HttpServletRequest request) {

        Student student = new Student();

        student.setFullName(request.getParameter("fullName"));
        student.setEmail(request.getParameter("email"));
        student.setEnrollmentNumber(
                request.getParameter("enrollmentNumber"));

        student.setDepartmentId(Integer.parseInt(
                request.getParameter("departmentId")));

        student.setSemester(Integer.parseInt(
                request.getParameter("semester")));

        student.setAdmissionYear(Integer.parseInt(
                request.getParameter("admissionYear")));

        student.setPhone(request.getParameter("phone"));
        student.setDateOfBirth(
                request.getParameter("dateOfBirth"));

        String cgpaValue = request.getParameter("cgpa");

        if (cgpaValue == null || cgpaValue.isBlank()) {
            throw new IllegalArgumentException("CGPA is required.");
        }

        double cgpa = Double.parseDouble(cgpaValue);

        if (cgpa < 0 || cgpa > 10) {
            throw new IllegalArgumentException(
                    "CGPA must be between 0 and 10.");
        }

        student.setCgpa(cgpa);

        return student;
    }
}
