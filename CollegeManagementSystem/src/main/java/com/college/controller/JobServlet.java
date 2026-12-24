
package com.college.controller;

import java.io.IOException;
import java.sql.Date;
import java.util.List;

import com.college.dao.CompanyDAO;
import com.college.dao.JobDAO;
import com.college.model.Company;
import com.college.model.Job;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/jobs")
public class JobServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private JobDAO jobDAO;

    @Override
    public void init() {
        jobDAO = new JobDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("user") == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String role = (String) session.getAttribute("userRole");

        if (!"ADMIN".equals(role) &&
                !"PLACEMENT_OFFICER".equals(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Access denied.");
            return;
        }

        try {
            List<Job> jobs = jobDAO.getAllJobs();
            List<Company> companies =
                    new CompanyDAO().getAllCompanies();

            request.setAttribute("jobs", jobs);
            request.setAttribute("companies", companies);

            request.getRequestDispatcher("jobs.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500, "Unable to load jobs.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("user") == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String role = (String) session.getAttribute("userRole");

        if (!"ADMIN".equals(role) &&
                !"PLACEMENT_OFFICER".equals(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Access denied.");
            return;
        }

        try {
            String action = request.getParameter("action");

            if ("add".equals(action) || "update".equals(action)) {

                Job job = new Job();

                job.setCompanyId(Integer.parseInt(
                        request.getParameter("companyId")));

                job.setJobTitle(request.getParameter("jobTitle").trim());
                job.setJobDescription(
                        request.getParameter("jobDescription"));
                job.setJobType(request.getParameter("jobType"));
                job.setRequiredSkills(
                        request.getParameter("requiredSkills"));
                job.setMinimumCgpa(Double.parseDouble(
                        request.getParameter("minimumCgpa")));
                job.setEligibleBranch(
                        request.getParameter("eligibleBranch"));
                job.setPackageAmount(Double.parseDouble(
                        request.getParameter("packageAmount")));
                job.setApplicationDeadline(Date.valueOf(
                        request.getParameter("applicationDeadline")));
                job.setStatus(request.getParameter("status"));

                if (job.getJobTitle().isEmpty()
                        || job.getMinimumCgpa() < 0
                        || job.getMinimumCgpa() > 10
                        || job.getPackageAmount() < 0
                        || !("FULL_TIME".equals(job.getJobType())
                        || "INTERNSHIP".equals(job.getJobType()))
                        || !("OPEN".equals(job.getStatus())
                        || "CLOSED".equals(job.getStatus()))) {
                    response.sendError(400, "Invalid job details.");
                    return;
                }

                if ("add".equals(action)) {
                    jobDAO.addJob(job);
                } else {
                    job.setJobId(Integer.parseInt(
                            request.getParameter("jobId")));
                    jobDAO.updateJob(job);
                }

            } else if ("delete".equals(action)) {

                int jobId = Integer.parseInt(
                        request.getParameter("jobId"));

                jobDAO.deleteJob(jobId);

            } else {
                response.sendError(400, "Invalid action.");
                return;
            }

            response.sendRedirect("jobs");

        } catch (IllegalArgumentException e) {
            response.sendError(400,
                    "Please enter valid job details.");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500,
                    "Job operation failed. Check server console.");
        }
    }
}
