
package com.college.controller;

import java.io.IOException;
import java.util.List;

import com.college.dao.DepartmentDAO;
import com.college.model.Department;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/departments")
public class DepartmentServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private DepartmentDAO departmentDAO;

    @Override
    public void init() {
        departmentDAO = new DepartmentDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
                         throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null
                || !"ADMIN".equals(session.getAttribute("userRole"))) {
            response.sendRedirect("index.jsp");
            return;
        }

        List<Department> departments =
                departmentDAO.getAllDepartments();

        request.setAttribute("departments", departments);

        request.getRequestDispatcher("departments.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
                          throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null
                || !"ADMIN".equals(session.getAttribute("userRole"))) {
            response.sendRedirect("index.jsp");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        boolean success = false;

        try {
            if ("add".equals(action)) {

                String name = request.getParameter("departmentName");
                String code = request.getParameter("departmentCode");

                if (name != null && code != null
                        && !name.trim().isEmpty()
                        && !code.trim().isEmpty()) {

                    Department department = new Department();
                    department.setDepartmentName(name.trim());
                    department.setDepartmentCode(code.trim());

                    success = departmentDAO.addDepartment(department);
                }

            } else if ("update".equals(action)) {

                int id = Integer.parseInt(
                        request.getParameter("departmentId"));

                String name = request.getParameter("departmentName");
                String code = request.getParameter("departmentCode");

                if (name != null && code != null
                        && !name.trim().isEmpty()
                        && !code.trim().isEmpty()) {

                    Department department = new Department(
                            id, name.trim(), code.trim());

                    success = departmentDAO.updateDepartment(department);
                }

            } else if ("delete".equals(action)) {

                int id = Integer.parseInt(
                        request.getParameter("departmentId"));

                success = departmentDAO.deleteDepartment(id);
            }

        } catch (NumberFormatException e) {
            success = false;
        }

        response.sendRedirect("departments?status="
                + (success ? "success" : "error"));
    }
}
