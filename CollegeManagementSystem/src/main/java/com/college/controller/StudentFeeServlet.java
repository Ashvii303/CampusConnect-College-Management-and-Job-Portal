
package com.college.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;

import com.college.dao.StudentFeeDAO;
import com.college.dao.StudentDAO;
import com.college.dao.FeeStructureDAO;

import com.college.model.StudentFee;
import com.college.model.Student;
import com.college.model.FeeStructure;
import java.sql.SQLException;

import com.college.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/student-fees")
public class StudentFeeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final StudentFeeDAO feeDAO = new StudentFeeDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            !"ADMIN".equals(session.getAttribute("userRole"))) {

            response.sendRedirect("index.jsp");
            return;
        }

        StudentDAO studentDAO = new StudentDAO();
        FeeStructureDAO structureDAO = new FeeStructureDAO();

        List<Student> students = studentDAO.getAllStudents();

        List<FeeStructure> feeStructures =
                structureDAO.getAllFeeStructures();

        request.setAttribute("students", students);
        request.setAttribute("feeStructures", feeStructures);

        request.setAttribute(
                "studentFees",
                feeDAO.getAllStudentFees()
        );

        request.getRequestDispatcher("student-fees.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            !"ADMIN".equals(session.getAttribute("userRole"))) {

            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");

        try {

            if ("add".equals(action) || "update".equals(action)) {

                int studentId = Integer.parseInt(
                        request.getParameter("studentId")
                );

                int structureId = Integer.parseInt(
                        request.getParameter("feeStructureId")
                );

                String dueDateText = request.getParameter("dueDate");

                java.sql.Date dueDate = null;

                if (dueDateText != null && !dueDateText.isBlank()) {
                    dueDate = java.sql.Date.valueOf(dueDateText);
                }

                // Get the official fee amount from the database.
                double officialAmount;

                String sql =
                        "SELECT total_fee FROM fee_structures " +
                        "WHERE fee_structure_id = ?";

                try (Connection con = DBConnection.getConnection()) {

                    if (con == null) {
                        response.sendError(
                                500,
                                "Database connection failed."
                        );
                        return;
                    }

                    try (PreparedStatement ps = con.prepareStatement(sql)) {

                        ps.setInt(1, structureId);

                        try (ResultSet rs = ps.executeQuery()) {

                            if (!rs.next()) {
                                response.sendError(
                                        400,
                                        "Invalid fee structure."
                                );
                                return;
                            }

                            officialAmount = rs.getDouble("total_fee");
                        }
                    }
                }

                StudentFee fee = new StudentFee();

                fee.setStudentId(studentId);
                fee.setFeeStructureId(structureId);
                fee.setTotalAmount(officialAmount);
                fee.setDueDate(dueDate);

                boolean success;

                if ("add".equals(action)) {

                    fee.setPaidAmount(0);
                    fee.setPaymentStatus("PENDING");

                    success = feeDAO.assignFee(fee);

                } else {

                    int feeId = Integer.parseInt(
                            request.getParameter("studentFeeId")
                    );

                    // Check whether payments already exist.
                    String checkSql =
                            "SELECT paid_amount FROM student_fees " +
                            "WHERE student_fee_id = ?";

                    try (Connection con = DBConnection.getConnection()) {

                        if (con == null) {
                            response.sendError(
                                    500,
                                    "Database connection failed."
                            );
                            return;
                        }

                        try (PreparedStatement ps =
                                     con.prepareStatement(checkSql)) {

                            ps.setInt(1, feeId);

                            try (ResultSet rs = ps.executeQuery()) {

                                if (!rs.next()) {
                                    response.sendError(
                                            400,
                                            "Student fee record not found."
                                    );
                                    return;
                                }

                                if (rs.getDouble("paid_amount") > 0) {
                                    response.sendError(
                                            400,
                                            "Cannot edit a fee record after payments."
                                    );
                                    return;
                                }
                            }
                        }
                    }

                    fee.setStudentFeeId(feeId);

                    success = feeDAO.updateStudentFee(fee);
                }

                if (!success) {
                    response.sendError(
                            400,
                            "Unable to save fee. Check whether this student already has this fee structure."
                    );
                    return;
                }

            } else if ("delete".equals(action)) {

                int id = Integer.parseInt(
                        request.getParameter("studentFeeId")
                );

                boolean success = feeDAO.deleteStudentFee(id);

                if (!success) {
                    response.sendError(
                            400,
                            "Unable to delete fee. Payment records may already exist."
                    );
                    return;
                }

            } else {

                response.sendError(400, "Invalid action.");
                return;
            }
        } catch (IllegalArgumentException e) {

            response.sendError(
                    400,
                    "Please enter valid fee details."
            );
            return;

        } catch (SQLException e) {

            e.printStackTrace();

            response.sendError(
                    500,
                    "Database operation failed. Please check the server console."
            );
            return;
        }

        response.sendRedirect("student-fees");
    }
}
