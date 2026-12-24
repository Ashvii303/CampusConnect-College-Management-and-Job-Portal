
package com.college.dao;

import com.college.model.Application;
import com.college.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ApplicationDAO {

    // Apply only if the student meets all job eligibility conditions.
    // studentId here means students.student_id, not users.user_id.
    public boolean applyForJob(int studentId, int jobId) {

        String sql = """
            INSERT INTO applications (student_id, job_id)
            SELECT s.student_id, j.job_id
            FROM students s
            JOIN jobs j ON j.job_id = ?
            LEFT JOIN departments d
                ON s.department_id = d.department_id
            WHERE s.student_id = ?
              AND j.status = 'OPEN'
              AND j.application_deadline >= CURDATE()

              AND (
                    j.minimum_cgpa IS NULL
                    OR (
                        s.cgpa IS NOT NULL
                        AND s.cgpa >= j.minimum_cgpa
                    )
                  )

              AND (
                    j.eligible_branch IS NULL
                    OR TRIM(j.eligible_branch) = ''
                    OR UPPER(TRIM(j.eligible_branch)) = 'ALL'
                    OR UPPER(TRIM(j.eligible_branch)) =
                       UPPER(TRIM(d.department_code))
                    OR UPPER(TRIM(j.eligible_branch)) =
                       UPPER(TRIM(d.department_name))
                  )

              AND NOT EXISTS (
                    SELECT 1
                    FROM applications a
                    WHERE a.student_id = s.student_id
                      AND a.job_id = j.job_id
                  )
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, jobId);
                ps.setInt(2, studentId);

                return ps.executeUpdate() == 1;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // Get applications submitted by a particular student
    public List<Application> getApplicationsByStudent(int studentId) {

        List<Application> applications = new ArrayList<>();

        String sql = """
            SELECT a.*, j.job_title, c.company_name
            FROM applications a
            JOIN jobs j ON a.job_id = j.job_id
            JOIN companies c ON j.company_id = c.company_id
            WHERE a.student_id = ?
            ORDER BY a.application_date DESC
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return applications;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, studentId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Application app = new Application();

                        app.setApplicationId(
                                rs.getInt("application_id"));
                        app.setStudentId(
                                rs.getInt("student_id"));
                        app.setJobId(
                                rs.getInt("job_id"));
                        app.setJobTitle(
                                rs.getString("job_title"));
                        app.setCompanyName(
                                rs.getString("company_name"));
                        app.setApplicationDate(
                                rs.getTimestamp("application_date"));
                        app.setApplicationStatus(
                                rs.getString("application_status"));

                        applications.add(app);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return applications;
    }

    // Get all applications for Admin and Placement Officer
    public List<Application> getAllApplications() {

        List<Application> applications = new ArrayList<>();

        String sql = """
            SELECT a.*, u.full_name, s.enrollment_number,
                   j.job_title, c.company_name
            FROM applications a
            JOIN students s ON a.student_id = s.student_id
            JOIN users u ON s.user_id = u.user_id
            JOIN jobs j ON a.job_id = j.job_id
            JOIN companies c ON j.company_id = c.company_id
            ORDER BY a.application_date DESC
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return applications;
            }

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Application app = new Application();

                    app.setApplicationId(
                            rs.getInt("application_id"));
                    app.setStudentId(
                            rs.getInt("student_id"));
                    app.setStudentName(
                            rs.getString("full_name"));
                    app.setEnrollmentNumber(
                            rs.getString("enrollment_number"));
                    app.setJobId(
                            rs.getInt("job_id"));
                    app.setJobTitle(
                            rs.getString("job_title"));
                    app.setCompanyName(
                            rs.getString("company_name"));
                    app.setApplicationDate(
                            rs.getTimestamp("application_date"));
                    app.setApplicationStatus(
                            rs.getString("application_status"));

                    applications.add(app);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return applications;
    }

    // Update application status
    public boolean updateApplicationStatus(
            int applicationId, String status) {

        if (status == null ||
            !status.matches("APPLIED|SHORTLISTED|REJECTED|SELECTED")) {

            return false;
        }

        String sql = """
            UPDATE applications
            SET application_status = ?
            WHERE application_id = ?
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, status);
                ps.setInt(2, applicationId);

                return ps.executeUpdate() == 1;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
