
package com.college.controller;

import java.io.IOException;
import java.sql.Date;

import com.college.dao.CourseDAO;
import com.college.dao.ExamDAO;
import com.college.model.Exam;
import com.college.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/exams")
public class ExamServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private ExamDAO examDAO;
    private CourseDAO courseDAO;

    @Override
    public void init() {
        examDAO = new ExamDAO();
        courseDAO = new CourseDAO();
    }

    private boolean isAdmin(HttpServletRequest request,
                            HttpServletResponse response)
                            throws IOException {

        HttpSession session = request.getSession(false);
        User user = session == null ? null
                : (User) session.getAttribute("user");

        if (user == null || !"ADMIN".equals(user.getRole())) {
            response.sendRedirect("index.jsp");
            return false;
        }

        return true;
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
                         throws ServletException, IOException {

        if (!isAdmin(request, response)) {
            return;
        }

        request.setAttribute("exams", examDAO.getAllExams());
        request.setAttribute("courses", courseDAO.getAllCourses());

        request.getRequestDispatcher("exams.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
                          throws ServletException, IOException {

        if (!isAdmin(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        boolean success = false;

        try {
            if ("add".equals(action) || "update".equals(action)) {

                Exam exam = new Exam();

                if ("update".equals(action)) {
                    exam.setExamId(
                        Integer.parseInt(request.getParameter("examId"))
                    );
                }

                exam.setExamName(request.getParameter("examName"));
                exam.setCourseId(
                    Integer.parseInt(request.getParameter("courseId"))
                );
                exam.setSemester(
                    Integer.parseInt(request.getParameter("semester"))
                );
                exam.setExamDate(
                    Date.valueOf(request.getParameter("examDate"))
                );
                exam.setTotalMarks(
                    Double.parseDouble(request.getParameter("totalMarks"))
                );

                if (exam.getTotalMarks() <= 0) {
                    throw new IllegalArgumentException("Invalid total marks");
                }

                if ("add".equals(action)) {
                    success = examDAO.addExam(exam);
                } else {
                    success = examDAO.updateExam(exam);
                }

            } else if ("delete".equals(action)) {

                int examId = Integer.parseInt(
                    request.getParameter("examId")
                );

                success = examDAO.deleteExam(examId);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect(
            "exams?status=" + (success ? "success" : "error")
        );
    }
}
