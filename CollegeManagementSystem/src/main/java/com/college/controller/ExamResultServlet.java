
package com.college.controller;

import java.io.IOException;

import com.college.dao.ExamDAO;
import com.college.dao.ExamResultDAO;
import com.college.dao.StudentDAO;
import com.college.model.Exam;
import com.college.model.ExamResult;
import com.college.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/exam-results")
public class ExamResultServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private ExamResultDAO resultDAO;
    private ExamDAO examDAO;
    private StudentDAO studentDAO;

    @Override
    public void init() {
        resultDAO = new ExamResultDAO();
        examDAO = new ExamDAO();
        studentDAO = new StudentDAO();
    }

    private User getLoggedInUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return null;
        }

        return (User) session.getAttribute("user");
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

        String role = user.getRole();

        // STUDENT: View own results
        if ("STUDENT".equalsIgnoreCase(role)) {

            request.setAttribute(
                "results",
                resultDAO.getResultsByUserId(user.getUserId())
            );

            request.getRequestDispatcher("student-results.jsp")
                   .forward(request, response);

            return;
        }

        // FACULTY: View results of assigned courses only
        if ("FACULTY".equalsIgnoreCase(role)) {

            request.setAttribute(
                "results",
                resultDAO.getResultsByFacultyUserId(user.getUserId())
            );

            request.getRequestDispatcher("faculty-results.jsp")
                   .forward(request, response);

            return;
        }

        // ADMIN: View all results and manage them
        if ("ADMIN".equalsIgnoreCase(role)) {

            request.setAttribute("results", resultDAO.getAllResults());
            request.setAttribute("exams", examDAO.getAllExams());
            request.setAttribute("students", studentDAO.getAllStudents());

            request.getRequestDispatcher("exam-results.jsp")
                   .forward(request, response);

            return;
        }

        response.sendError(
            HttpServletResponse.SC_FORBIDDEN,
            "You are not authorized to view exam results."
        );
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

        // Only Admin can modify results
        if (!"ADMIN".equalsIgnoreCase(user.getRole())) {

            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "You are not authorized to modify results."
            );

            return;
        }

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        boolean success = false;

        try {

            if ("add".equals(action) || "update".equals(action)) {

                ExamResult result = new ExamResult();

                if ("update".equals(action)) {
                    result.setResultId(
                        Integer.parseInt(request.getParameter("resultId"))
                    );
                }

                result.setExamId(
                    Integer.parseInt(request.getParameter("examId"))
                );

                result.setStudentId(
                    Integer.parseInt(request.getParameter("studentId"))
                );

                result.setObtainedMarks(
                    Double.parseDouble(
                        request.getParameter("obtainedMarks")
                    )
                );

                result.setRemarks(request.getParameter("remarks"));

                if (result.getObtainedMarks() < 0) {
                    throw new IllegalArgumentException(
                        "Marks cannot be negative."
                    );
                }

                double totalMarks = -1;

                for (Exam exam : examDAO.getAllExams()) {

                    if (exam.getExamId() == result.getExamId()) {
                        totalMarks = exam.getTotalMarks();
                        break;
                    }
                }

                if (totalMarks < 0) {
                    throw new IllegalArgumentException(
                        "Invalid exam selected."
                    );
                }

                if (result.getObtainedMarks() > totalMarks) {
                    throw new IllegalArgumentException(
                        "Obtained marks cannot exceed total marks."
                    );
                }

                if ("add".equals(action)) {
                    success = resultDAO.addResult(result);
                } else {
                    success = resultDAO.updateResult(result);
                }

            } else if ("delete".equals(action)) {

                int resultId = Integer.parseInt(
                    request.getParameter("resultId")
                );

                success = resultDAO.deleteResult(resultId);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect(
            "exam-results?status=" + (success ? "success" : "error")
        );
    }
}
