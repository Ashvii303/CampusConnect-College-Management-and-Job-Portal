
package com.college.dao;

import com.college.model.Job;
import com.college.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class StudentJobDAO {

    // Pass the logged-in user's user_id, not student_id.
    public List<Job> getAvailableJobs(int userId) {

        List<Job> jobs = new ArrayList<>();

        String sql = """
            SELECT j.*, c.company_name
            FROM jobs j
            JOIN companies c ON j.company_id = c.company_id
            JOIN students s ON s.user_id = ?
            LEFT JOIN departments d ON s.department_id = d.department_id
            WHERE j.status = 'OPEN'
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
            ORDER BY j.application_deadline ASC
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return jobs;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Job job = new Job();

                        job.setJobId(rs.getInt("job_id"));
                        job.setCompanyId(rs.getInt("company_id"));
                        job.setCompanyName(rs.getString("company_name"));
                        job.setJobTitle(rs.getString("job_title"));
                        job.setJobDescription(
                                rs.getString("job_description"));
                        job.setJobType(rs.getString("job_type"));
                        job.setRequiredSkills(
                                rs.getString("required_skills"));
                        job.setMinimumCgpa(
                                rs.getDouble("minimum_cgpa"));
                        job.setEligibleBranch(
                                rs.getString("eligible_branch"));
                        job.setPackageAmount(
                                rs.getDouble("package_amount"));
                        job.setApplicationDeadline(
                                rs.getDate("application_deadline"));
                        job.setStatus(rs.getString("status"));

                        jobs.add(job);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return jobs;
    }
}
