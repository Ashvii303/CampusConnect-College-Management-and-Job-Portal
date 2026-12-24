
package com.college.controller;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.college.dao.UserDAO;
import com.college.model.User;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private UserDAO userDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
                          throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        if (email == null || password == null || role == null) {
            response.sendRedirect("index.jsp?error=invalid");
            return;
        }

        User user = userDAO.authenticate(email, password, role);

        if (user != null) {

            HttpSession oldSession = request.getSession(false);

            if (oldSession != null) {
                oldSession.invalidate();
            }

            HttpSession session = request.getSession(true);

            session.setAttribute("user", user);
            session.setAttribute("userId", user.getUserId());
            session.setAttribute("userRole", user.getRole());

            String userRole = user.getRole();

            if ("ADMIN".equalsIgnoreCase(userRole)) {
                response.sendRedirect("dashboard.jsp");

            } else if ("FACULTY".equalsIgnoreCase(userRole)) {
                response.sendRedirect("faculty-dashboard.jsp");

            } else if ("STUDENT".equalsIgnoreCase(userRole)) {
                response.sendRedirect("dashboard.jsp");

            } else {
                session.invalidate();
                response.sendRedirect("index.jsp?error=invalid");
            }

        } else {
            response.sendRedirect("index.jsp?error=invalid");
        }
    }
}
