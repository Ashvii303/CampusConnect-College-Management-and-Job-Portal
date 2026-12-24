
package com.college.controller;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.college.dao.FacultyDAO;
import com.college.dao.DepartmentDAO;
import com.college.model.Faculty;
import com.college.model.User;

@WebServlet("/faculty")
public class FacultyServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private FacultyDAO facultyDAO;
    private DepartmentDAO departmentDAO;

    @Override
    public void init() {
        facultyDAO = new FacultyDAO();
        departmentDAO = new DepartmentDAO();
    }

    private boolean isAdmin(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session == null) {
            return false;
        }

        Object obj = session.getAttribute("user");

        return obj instanceof User
                && "ADMIN".equals(((User) obj).getRole());
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
                         throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect("index.jsp");
            return;
        }

        request.setAttribute(
                "facultyList", facultyDAO.getAllFaculty());

        request.setAttribute(
                "departments", departmentDAO.getAllDepartments());

        request.getRequestDispatcher(
                "faculty.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
                          throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!isAdmin(request)) {
            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");

        try {

            if ("add".equals(action)) {

                Faculty faculty = readFaculty(request);

                String password = request.getParameter("password");

                if (password == null || password.length() < 8) {
                    response.sendRedirect(
                            "faculty?status=invalidpassword");
                    return;
                }

                boolean success =
                        facultyDAO.addFaculty(faculty, password);

                response.sendRedirect(
                        "faculty?status="
                        + (success ? "success" : "error"));

            } else if ("update".equals(action)) {

                Faculty faculty = readFaculty(request);

                faculty.setFacultyId(Integer.parseInt(
                        request.getParameter("facultyId")));

                faculty.setUserId(Integer.parseInt(
                        request.getParameter("userId")));

                boolean success =
                        facultyDAO.updateFaculty(faculty);

                response.sendRedirect(
                        "faculty?status="
                        + (success ? "updated" : "error"));

            } else if ("delete".equals(action)) {

                int facultyId = Integer.parseInt(
                        request.getParameter("facultyId"));

                boolean success =
                        facultyDAO.deleteFaculty(facultyId);

                response.sendRedirect(
                        "faculty?status="
                        + (success ? "deleted" : "error"));

            } else {

                response.sendRedirect("faculty?status=error");
            }

        } catch (Exception e) {

            e.printStackTrace();
            response.sendRedirect("faculty?status=error");
        }
    }

    private Faculty readFaculty(HttpServletRequest request) {

        Faculty faculty = new Faculty();

        faculty.setFullName(request.getParameter("fullName"));
        faculty.setEmail(request.getParameter("email"));
        faculty.setEmployeeId(request.getParameter("employeeId"));

        faculty.setDepartmentId(Integer.parseInt(
                request.getParameter("departmentId")));

        faculty.setPhone(request.getParameter("phone"));
        faculty.setDesignation(request.getParameter("designation"));

        return faculty;
    }
}
