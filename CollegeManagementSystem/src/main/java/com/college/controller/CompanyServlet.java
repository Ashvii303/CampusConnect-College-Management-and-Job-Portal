
package com.college.controller;

import java.io.IOException;
import java.util.List;

import com.college.dao.CompanyDAO;
import com.college.model.Company;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/companies")
public class CompanyServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final CompanyDAO companyDAO = new CompanyDAO();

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

        List<Company> companies = companyDAO.getAllCompanies();

        request.setAttribute("companies", companies);

        request.getRequestDispatcher("companies.jsp")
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

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        try {

            if ("add".equals(action)) {

                Company company = new Company();

                company.setCompanyName(
                        request.getParameter("companyName").trim());

                company.setEmail(
                        request.getParameter("email").trim());

                company.setIndustry(
                        request.getParameter("industry"));

                company.setWebsite(
                        request.getParameter("website"));

                company.setLocation(
                        request.getParameter("location"));

                company.setDescription(
                        request.getParameter("description"));

                String password = request.getParameter("password");

                if (company.getCompanyName().isBlank()
                        || company.getEmail().isBlank()
                        || password == null
                        || password.length() < 8) {

                    response.sendError(
                            400,
                            "Enter company name, valid email and password of at least 8 characters."
                    );
                    return;
                }

                if (!companyDAO.addCompany(company, password)) {

                    response.sendError(
                            400,
                            "Company registration failed. Check whether the email already exists."
                    );
                    return;
                }

            } else if ("update".equals(action)) {

                Company company = new Company();

                company.setCompanyId(Integer.parseInt(
                        request.getParameter("companyId")));

                company.setUserId(Integer.parseInt(
                        request.getParameter("userId")));

                company.setCompanyName(
                        request.getParameter("companyName").trim());

                company.setIndustry(
                        request.getParameter("industry"));

                company.setWebsite(
                        request.getParameter("website"));

                company.setLocation(
                        request.getParameter("location"));

                company.setDescription(
                        request.getParameter("description"));

                if (company.getCompanyName().isBlank()) {
                    response.sendError(
                            400,
                            "Company name is required."
                    );
                    return;
                }

                if (!companyDAO.updateCompany(company)) {
                    response.sendError(
                            400,
                            "Unable to update company."
                    );
                    return;
                }

            } else if ("delete".equals(action)) {

                int companyId = Integer.parseInt(
                        request.getParameter("companyId"));

                if (!companyDAO.deleteCompany(companyId)) {
                    response.sendError(
                            400,
                            "Unable to delete company. Check whether jobs are linked to it."
                    );
                    return;
                }

            } else {

                response.sendError(400, "Invalid action.");
                return;
            }

        } catch (NumberFormatException | NullPointerException e) {

            response.sendError(
                    400,
                    "Please enter valid company details."
            );
            return;
        }

        response.sendRedirect("companies");
    }
}
