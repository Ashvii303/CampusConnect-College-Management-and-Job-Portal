
package com.college.controller;

import com.college.dao.ApplicationDAO;
import com.college.model.Application;
import com.college.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;

@WebServlet("/applications")
public class ApplicationServlet extends HttpServlet {

    private final ApplicationDAO applicationDAO = new ApplicationDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userRole") == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String role = (String) session.getAttribute("userRole");

        if ("STUDENT".equals(role)) {

            Integer userId = getSessionUserId(session);

            if (userId == null) {
                response.sendRedirect("index.jsp");
                return;
            }

            int studentId = getStudentId(userId);

            if (studentId == -1) {
                response.sendError(404, "Student profile not found.");
                return;
            }

            List<Application> applications =
                    applicationDAO.getApplicationsByStudent(studentId);

            request.setAttribute("applications", applications);

        } else if ("ADMIN".equals(role)
                || "PLACEMENT_OFFICER".equals(role)) {

            List<Application> applications =
                    applicationDAO.getAllApplications();

            request.setAttribute("applications", applications);

        } else {
            response.sendError(403, "Access denied.");
            return;
        }

        request.getRequestDispatcher("applications.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userRole") == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String role = (String) session.getAttribute("userRole");
        String action = request.getParameter("action");

        try {

            if ("STUDENT".equals(role)
                    && "apply".equals(action)) {

                Integer userId = getSessionUserId(session);

                if (userId == null) {
                    response.sendRedirect("index.jsp");
                    return;
                }

                int studentId = getStudentId(userId);

                if (studentId == -1) {
                    response.sendError(404,
                            "Student profile not found.");
                    return;
                }

                int jobId = Integer.parseInt(
                        request.getParameter("jobId"));

                boolean applied =
                        applicationDAO.applyForJob(studentId, jobId);

                if (!applied) {
                    response.sendRedirect(
                            "student-jobs?status=applicationFailed");
                    return;
                }

                response.sendRedirect(
                        "applications?status=success");
                return;

            } else if (("ADMIN".equals(role)
                    || "PLACEMENT_OFFICER".equals(role))
                    && "updateStatus".equals(action)) {

                int applicationId = Integer.parseInt(
                        request.getParameter("applicationId"));

                String status = request.getParameter("status");

                boolean updated =
                        applicationDAO.updateApplicationStatus(
                                applicationId, status);

                if (!updated) {
                    response.sendError(400,
                            "Unable to update application status.");
                    return;
                }

                response.sendRedirect("applications?status=updated");
                return;

            } else {
                response.sendError(403, "Access denied.");
                return;
            }

        } catch (NumberFormatException e) {
            response.sendError(400, "Invalid input.");
        }
    }

    private Integer getSessionUserId(HttpSession session) {

        Object value = session.getAttribute("userId");

        if (value == null) {
            return null;
        }

        try {
            return Integer.parseInt(value.toString());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private int getStudentId(int userId) {

        String sql =
                "SELECT student_id FROM students WHERE user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return -1;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        return rs.getInt("student_id");
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return -1;
    }
}
