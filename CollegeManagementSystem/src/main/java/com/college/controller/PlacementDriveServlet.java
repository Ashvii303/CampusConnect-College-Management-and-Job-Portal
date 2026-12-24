
package com.college.controller;

import java.io.IOException;
import java.sql.Date;
import java.util.List;

import com.college.dao.CompanyDAO;
import com.college.dao.JobDAO;
import com.college.dao.PlacementDriveDAO;
import com.college.model.Company;
import com.college.model.Job;
import com.college.model.PlacementDrive;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/placement-drives")
public class PlacementDriveServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private PlacementDriveDAO driveDAO;

    @Override
    public void init() {
        driveDAO = new PlacementDriveDAO();
    }

    private boolean hasAccess(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("user") == null) {
            return false;
        }

        String role = (String) session.getAttribute("userRole");

        return "ADMIN".equals(role)
                || "PLACEMENT_OFFICER".equals(role);
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!hasAccess(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Access denied. Please log in with an authorized account.");
            return;
        }

        try {
            List<PlacementDrive> drives = driveDAO.getAllDrives();
            List<Company> companies =
                    new CompanyDAO().getAllCompanies();
            List<Job> jobs = new JobDAO().getAllJobs();

            request.setAttribute("drives", drives);
            request.setAttribute("companies", companies);
            request.setAttribute("jobs", jobs);

            request.getRequestDispatcher("placement-drives.jsp")
                   .forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500,
                    "Unable to load placement drives.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        if (!hasAccess(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Access denied.");
            return;
        }

        try {
            String action = request.getParameter("action");

            if ("add".equals(action) || "update".equals(action)) {

                PlacementDrive drive = new PlacementDrive();

                drive.setCompanyId(Integer.parseInt(
                        request.getParameter("companyId")));

                drive.setDriveName(
                        request.getParameter("driveName").trim());

                String jobId = request.getParameter("jobId");

                drive.setJobId(
                        jobId == null || jobId.isBlank()
                        ? 0 : Integer.parseInt(jobId));

                drive.setDriveDate(Date.valueOf(
                        request.getParameter("driveDate")));

                drive.setRegistrationDeadline(Date.valueOf(
                        request.getParameter("registrationDeadline")));

                drive.setVenue(request.getParameter("venue"));
                drive.setDescription(
                        request.getParameter("description"));

                drive.setStatus(request.getParameter("status"));

                if (drive.getDriveName().isEmpty()
                        || !isValidStatus(drive.getStatus())
                        || drive.getDriveDate() == null
                        || drive.getRegistrationDeadline() == null
                        || drive.getRegistrationDeadline()
                                .after(drive.getDriveDate())) {

                    response.sendError(400,
                            "Please enter valid placement drive details.");
                    return;
                }

                if ("add".equals(action)) {
                    driveDAO.addDrive(drive);
                } else {
                    drive.setDriveId(Integer.parseInt(
                            request.getParameter("driveId")));
                    driveDAO.updateDrive(drive);
                }

            } else if ("delete".equals(action)) {

                int driveId = Integer.parseInt(
                        request.getParameter("driveId"));

                driveDAO.deleteDrive(driveId);

            } else {
                response.sendError(400, "Invalid action.");
                return;
            }

            response.sendRedirect("placement-drives");

        } catch (IllegalArgumentException e) {
            response.sendError(400,
                    "Please enter valid dates and drive details.");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500,
                    "Placement drive operation failed.");
        }
    }

    private boolean isValidStatus(String status) {
        return "UPCOMING".equals(status)
                || "ONGOING".equals(status)
                || "COMPLETED".equals(status)
                || "CANCELLED".equals(status);
    }
}
