
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.Job;
import com.college.util.DBConnection;

public class JobDAO {

    public boolean addJob(Job job) {

        String sql = "INSERT INTO jobs "
                + "(company_id, job_title, job_description, job_type, "
                + "required_skills, minimum_cgpa, eligible_branch, "
                + "package_amount, application_deadline, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, job.getCompanyId());
                ps.setString(2, job.getJobTitle());
                ps.setString(3, job.getJobDescription());
                ps.setString(4, job.getJobType());
                ps.setString(5, job.getRequiredSkills());
                ps.setDouble(6, job.getMinimumCgpa());
                ps.setString(7, job.getEligibleBranch());
                ps.setDouble(8, job.getPackageAmount());
                ps.setDate(9, job.getApplicationDeadline());
                ps.setString(10, job.getStatus());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public List<Job> getAllJobs() {

        List<Job> jobs = new ArrayList<>();

        String sql = "SELECT j.*, c.company_name "
                + "FROM jobs j "
                + "JOIN companies c ON j.company_id = c.company_id "
                + "ORDER BY j.job_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return jobs;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Job job = new Job();

                    job.setJobId(rs.getInt("job_id"));
                    job.setCompanyId(rs.getInt("company_id"));
                    job.setCompanyName(rs.getString("company_name"));
                    job.setJobTitle(rs.getString("job_title"));
                    job.setJobDescription(rs.getString("job_description"));
                    job.setJobType(rs.getString("job_type"));
                    job.setRequiredSkills(rs.getString("required_skills"));
                    job.setMinimumCgpa(rs.getDouble("minimum_cgpa"));
                    job.setEligibleBranch(rs.getString("eligible_branch"));
                    job.setPackageAmount(rs.getDouble("package_amount"));
                    job.setApplicationDeadline(
                            rs.getDate("application_deadline"));
                    job.setStatus(rs.getString("status"));

                    jobs.add(job);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return jobs;
    }

    public boolean updateJob(Job job) {

        String sql = "UPDATE jobs SET company_id=?, job_title=?, "
                + "job_description=?, job_type=?, required_skills=?, "
                + "minimum_cgpa=?, eligible_branch=?, package_amount=?, "
                + "application_deadline=?, status=? WHERE job_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, job.getCompanyId());
                ps.setString(2, job.getJobTitle());
                ps.setString(3, job.getJobDescription());
                ps.setString(4, job.getJobType());
                ps.setString(5, job.getRequiredSkills());
                ps.setDouble(6, job.getMinimumCgpa());
                ps.setString(7, job.getEligibleBranch());
                ps.setDouble(8, job.getPackageAmount());
                ps.setDate(9, job.getApplicationDeadline());
                ps.setString(10, job.getStatus());
                ps.setInt(11, job.getJobId());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean deleteJob(int jobId) {

        String sql = "DELETE FROM jobs WHERE job_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, jobId);
                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
}
