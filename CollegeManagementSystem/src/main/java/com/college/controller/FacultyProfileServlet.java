
package com.college.controller;

import java.io.IOException;

import com.college.dao.FacultyDAO;
import com.college.model.Faculty;
import com.college.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/faculty-profile")
public class FacultyProfileServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private FacultyDAO facultyDAO;

    @Override
    public void init() {
        facultyDAO = new FacultyDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
                         throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        if (!"FACULTY".equalsIgnoreCase(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Faculty faculty = facultyDAO.getFacultyByUserId(user.getUserId());

        if (faculty == null) {
            response.sendError(
                HttpServletResponse.SC_NOT_FOUND,
                "Faculty profile not found."
            );
            return;
        }

        request.setAttribute("faculty", faculty);

        request.getRequestDispatcher("faculty-profile.jsp")
               .forward(request, response);
    }
}
