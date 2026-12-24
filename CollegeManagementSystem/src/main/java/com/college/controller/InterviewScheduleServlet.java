
package com.college.controller;

import com.college.dao.InterviewScheduleDAO;
import com.college.model.Application;
import com.college.model.InterviewSchedule;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Date;
import java.sql.Time;
import java.time.LocalTime;
import java.util.List;

@WebServlet("/interview-schedules")
public class InterviewScheduleServlet extends HttpServlet {

    private final InterviewScheduleDAO interviewDAO =
            new InterviewScheduleDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String role = (String) session.getAttribute("userRole");

        // Student can view only their own interviews
        if ("STUDENT".equals(role)) {

            Object userIdObject = session.getAttribute("userId");

            if (userIdObject == null) {
                response.sendRedirect("index.jsp");
                return;
            }

            int userId;

            try {
                userId = Integer.parseInt(userIdObject.toString());
            } catch (NumberFormatException e) {
                response.sendError(400, "Invalid user session.");
                return;
            }

            List<InterviewSchedule> interviews =
                    interviewDAO.getInterviewsByUserId(userId);

            request.setAttribute("interviews", interviews);

            request.getRequestDispatcher("student-interviews.jsp")
                    .forward(request, response);

            return;
        }

        // Admin and Placement Officer retain management access
        if (!"ADMIN".equals(role)
                && !"PLACEMENT_OFFICER".equals(role)) {

            response.sendError(403, "Access denied.");
            return;
        }

        List<InterviewSchedule> interviews =
                interviewDAO.getAllInterviews();

        List<Application> eligibleApplications =
                interviewDAO.getEligibleApplications();

        request.setAttribute("interviews", interviews);
        request.setAttribute("eligibleApplications",
                eligibleApplications);

        request.getRequestDispatcher("interview-schedules.jsp")
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String role = (String) session.getAttribute("userRole");

        // Students cannot add, update, or delete interviews
        if (!"ADMIN".equals(role)
                && !"PLACEMENT_OFFICER".equals(role)) {

            response.sendError(403, "Access denied.");
            return;
        }

        String action = request.getParameter("action");

        try {

            if ("add".equals(action)) {

                InterviewSchedule interview = readInterview(request);

                if (!interviewDAO.addInterview(interview)) {
                    response.sendError(400,
                            "Unable to schedule interview. Check whether the application is shortlisted.");
                    return;
                }

            } else if ("update".equals(action)) {

                InterviewSchedule interview = readInterview(request);

                interview.setInterviewId(Integer.parseInt(
                        request.getParameter("interviewId")));

                if (!interviewDAO.updateInterview(interview)) {
                    response.sendError(400,
                            "Unable to update interview.");
                    return;
                }

            } else if ("delete".equals(action)) {

                int interviewId = Integer.parseInt(
                        request.getParameter("interviewId"));

                if (!interviewDAO.deleteInterview(interviewId)) {
                    response.sendError(400,
                            "Unable to delete interview.");
                    return;
                }

            } else {
                response.sendError(400, "Invalid action.");
                return;
            }

            response.sendRedirect("interview-schedules");

        } catch (IllegalArgumentException e) {

            response.sendError(400,
                    "Invalid interview details. Please check all fields.");
        }
    }

    private InterviewSchedule readInterview(
            HttpServletRequest request) {

        InterviewSchedule interview = new InterviewSchedule();

        int applicationId = Integer.parseInt(
                request.getParameter("applicationId"));

        String round = request.getParameter("interviewRound");
        String date = request.getParameter("interviewDate");
        String time = request.getParameter("interviewTime");
        String mode = request.getParameter("interviewMode");
        String status = request.getParameter("interviewStatus");
        String result = request.getParameter("interviewResult");
        String feedback = request.getParameter("feedback");

        if (applicationId <= 0
                || round == null || round.isBlank()
                || date == null || date.isBlank()
                || time == null || time.isBlank()
                || !("ONLINE".equals(mode)
                    || "OFFLINE".equals(mode))
                || !("SCHEDULED".equals(status)
                    || "COMPLETED".equals(status)
                    || "CANCELLED".equals(status))
                || !("PENDING".equals(result)
                    || "SELECTED".equals(result)
                    || "REJECTED".equals(result)
                    || "NEXT_ROUND".equals(result))) {

            throw new IllegalArgumentException(
                    "Invalid interview details.");
        }

        interview.setApplicationId(applicationId);
        interview.setInterviewRound(round.trim());
        interview.setInterviewDate(Date.valueOf(date));

        interview.setInterviewTime(
                Time.valueOf(LocalTime.parse(time)));

        interview.setInterviewMode(mode);
        interview.setVenueOrLink(
                request.getParameter("venueOrLink"));

        interview.setInterviewerName(
                request.getParameter("interviewerName"));

        interview.setInterviewStatus(status);
        interview.setRemarks(request.getParameter("remarks"));
        interview.setInterviewResult(result);
        interview.setFeedback(feedback);

        return interview;
    }
}
