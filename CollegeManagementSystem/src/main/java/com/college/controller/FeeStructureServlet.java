
package com.college.controller;

import java.io.IOException;

import com.college.dao.DepartmentDAO;
import com.college.model.Department;
import java.util.List;

import com.college.dao.FeeStructureDAO;
import com.college.model.FeeStructure;
import com.college.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;



@WebServlet("/fee-structures")
public class FeeStructureServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private FeeStructureDAO feeDAO = new FeeStructureDAO();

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

     // Load all departments for the dropdown
        DepartmentDAO departmentDAO = new DepartmentDAO();

        List<Department> departments =
                departmentDAO.getAllDepartments();

        request.setAttribute("departments", departments);

        // Load all fee structures
        request.setAttribute(
            "feeStructures",
            feeDAO.getAllFeeStructures()
        );

        // Open JSP page
        request.getRequestDispatcher("fee-structures.jsp")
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

                FeeStructure fee = new FeeStructure();

                fee.setDepartmentId(
                    Integer.parseInt(request.getParameter("departmentId"))
                );

                fee.setSemester(
                    Integer.parseInt(request.getParameter("semester"))
                );

                fee.setAcademicYear(
                    request.getParameter("academicYear")
                );

                fee.setTotalFee(
                    Double.parseDouble(request.getParameter("totalFee"))
                );

                fee.setDescription(
                    request.getParameter("description")
                );

                if (fee.getSemester() < 1 || fee.getSemester() > 8 ||
                    fee.getTotalFee() <= 0) {

                    response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid semester or fee amount."
                    );
                    return;
                }

                if ("add".equals(action)) {
                    feeDAO.addFeeStructure(fee);
                } else {
                    fee.setFeeStructureId(
                        Integer.parseInt(
                            request.getParameter("feeStructureId")
                        )
                    );
                    feeDAO.updateFeeStructure(fee);
                }

            } else if ("delete".equals(action)) {

                int id = Integer.parseInt(
                    request.getParameter("feeStructureId")
                );

                feeDAO.deleteFeeStructure(id);
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid input provided."
            );
            return;
        }

        response.sendRedirect("fee-structures");
    }
}
