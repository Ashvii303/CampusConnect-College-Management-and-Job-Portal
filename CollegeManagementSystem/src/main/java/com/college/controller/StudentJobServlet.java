
package com.college.controller;

import com.college.dao.StudentJobDAO;
import com.college.model.Job;
import com.college.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/student-jobs")
public class StudentJobServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final StudentJobDAO jobDAO = new StudentJobDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null) {
            System.out.println("DEBUG: No session found.");
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");

        if (user == null) {
            System.out.println("DEBUG: User object missing from session.");
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        System.out.println("DEBUG: User ID = " + user.getUserId());
        System.out.println("DEBUG: User Role = " + user.getRole());

        if (!"STUDENT".equalsIgnoreCase(user.getRole())) {
            System.out.println("DEBUG: Logged-in user is not a student.");
            response.sendRedirect(request.getContextPath() + "/dashboard.jsp");
            return;
        }

        List<Job> jobs = jobDAO.getAvailableJobs(user.getUserId());

        request.setAttribute("jobs", jobs);

        request.getRequestDispatcher("/student-jobs.jsp")
               .forward(request, response);
    }
}
