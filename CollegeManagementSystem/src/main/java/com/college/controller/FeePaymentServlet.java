
package com.college.controller;

import java.io.IOException;
import java.sql.Date;
import java.util.List;
import com.college.dao.StudentFeeDAO;
import com.college.model.StudentFee;

import com.college.dao.FeePaymentDAO;
import com.college.model.FeePayment;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/fee-payments")
public class FeePaymentServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private FeePaymentDAO paymentDAO = new FeePaymentDAO();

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

        FeePaymentDAO paymentDAO = new FeePaymentDAO();
        StudentFeeDAO studentFeeDAO = new StudentFeeDAO();

        List<FeePayment> payments = paymentDAO.getAllPayments();

        List<StudentFee> studentFees =
                studentFeeDAO.getAllStudentFees();

        request.setAttribute("payments", payments);
        request.setAttribute("studentFees", studentFees);

        request.getRequestDispatcher("fee-payments.jsp")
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

        try {

            FeePayment payment = new FeePayment();

            payment.setStudentFeeId(
                Integer.parseInt(
                    request.getParameter("studentFeeId")
                )
            );

            payment.setAmount(
                Double.parseDouble(
                    request.getParameter("amount")
                )
            );

            payment.setPaymentDate(
                Date.valueOf(
                    request.getParameter("paymentDate")
                )
            );

            payment.setPaymentMethod(
                request.getParameter("paymentMethod")
            );

            payment.setTransactionReference(
                request.getParameter("transactionReference")
            );

            if (payment.getStudentFeeId() <= 0 ||
                payment.getAmount() <= 0 ||
                !java.util.Arrays.asList(
                    "CASH", "UPI", "CARD", "BANK_TRANSFER"
                ).contains(payment.getPaymentMethod())) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid payment details."
                );
                return;
            }

            boolean success = paymentDAO.addPayment(payment);

            if (!success) {
                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Payment could not be recorded. Check the remaining fee balance."
                );
                return;
            }

        } catch (IllegalArgumentException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Please enter valid payment details."
            );
            return;
        }

        response.sendRedirect("fee-payments");
    }
}