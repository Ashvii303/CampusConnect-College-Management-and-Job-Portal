
package com.college.dao;

import com.college.model.InterviewSchedule;
import com.college.model.Application;
import com.college.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class InterviewScheduleDAO {

    // Add a new interview schedule
    public boolean addInterview(InterviewSchedule interview) {

        String sql = """
            INSERT INTO interview_schedules
            (application_id, interview_round, interview_date,
             interview_time, interview_mode, venue_or_link,
             interviewer_name, interview_status, remarks,
             interview_result, feedback)
            SELECT ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?
            FROM applications a
            WHERE a.application_id = ?
            AND a.application_status IN ('SHORTLISTED', 'SELECTED')
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, interview.getApplicationId());
                ps.setString(2, interview.getInterviewRound());
                ps.setDate(3, interview.getInterviewDate());
                ps.setTime(4, interview.getInterviewTime());
                ps.setString(5, interview.getInterviewMode());
                ps.setString(6, interview.getVenueOrLink());
                ps.setString(7, interview.getInterviewerName());
                ps.setString(8, interview.getInterviewStatus());
                ps.setString(9, interview.getRemarks());
                ps.setString(10, interview.getInterviewResult());
                ps.setString(11, interview.getFeedback());
                ps.setInt(12, interview.getApplicationId());

                return ps.executeUpdate() == 1;
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Get all interview schedules
    public List<InterviewSchedule> getAllInterviews() {

        List<InterviewSchedule> interviews = new ArrayList<>();

        String sql = """
            SELECT i.*, u.full_name, s.enrollment_number,
                   j.job_title, c.company_name
            FROM interview_schedules i
            JOIN applications a ON i.application_id = a.application_id
            JOIN students s ON a.student_id = s.student_id
            JOIN users u ON s.user_id = u.user_id
            JOIN jobs j ON a.job_id = j.job_id
            JOIN companies c ON j.company_id = c.company_id
            ORDER BY i.interview_date ASC, i.interview_time ASC
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return interviews;
            }

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    interviews.add(mapInterview(rs));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return interviews;
    }

    // Update interview schedule, result and feedback
    public boolean updateInterview(InterviewSchedule interview) {

        String sql = """
            UPDATE interview_schedules
            SET application_id = ?,
                interview_round = ?,
                interview_date = ?,
                interview_time = ?,
                interview_mode = ?,
                venue_or_link = ?,
                interviewer_name = ?,
                interview_status = ?,
                remarks = ?,
                interview_result = ?,
                feedback = ?
            WHERE interview_id = ?
            AND EXISTS (
                SELECT 1
                FROM applications a
                WHERE a.application_id = ?
                AND a.application_status IN ('SHORTLISTED', 'SELECTED')
            )
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, interview.getApplicationId());
                ps.setString(2, interview.getInterviewRound());
                ps.setDate(3, interview.getInterviewDate());
                ps.setTime(4, interview.getInterviewTime());
                ps.setString(5, interview.getInterviewMode());
                ps.setString(6, interview.getVenueOrLink());
                ps.setString(7, interview.getInterviewerName());
                ps.setString(8, interview.getInterviewStatus());
                ps.setString(9, interview.getRemarks());
                ps.setString(10, interview.getInterviewResult());
                ps.setString(11, interview.getFeedback());
                ps.setInt(12, interview.getInterviewId());
                ps.setInt(13, interview.getApplicationId());

                return ps.executeUpdate() == 1;
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Delete interview schedule
    public boolean deleteInterview(int interviewId) {

        String sql = """
            DELETE FROM interview_schedules
            WHERE interview_id = ?
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, interviewId);

                return ps.executeUpdate() == 1;
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Get eligible applications for interview scheduling
    public List<Application> getEligibleApplications() {

        List<Application> applications = new ArrayList<>();

        String sql = """
            SELECT a.application_id,
                   s.student_id,
                   u.full_name,
                   s.enrollment_number,
                   j.job_title,
                   c.company_name,
                   a.application_status
            FROM applications a
            JOIN students s ON a.student_id = s.student_id
            JOIN users u ON s.user_id = u.user_id
            JOIN jobs j ON a.job_id = j.job_id
            JOIN companies c ON j.company_id = c.company_id
            WHERE a.application_status IN ('SHORTLISTED', 'SELECTED')
            ORDER BY a.application_id DESC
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
                        rs.getInt("application_id")
                    );

                    app.setStudentId(
                        rs.getInt("student_id")
                    );

                    app.setStudentName(
                        rs.getString("full_name")
                    );

                    app.setEnrollmentNumber(
                        rs.getString("enrollment_number")
                    );

                    app.setJobTitle(
                        rs.getString("job_title")
                    );

                    app.setCompanyName(
                        rs.getString("company_name")
                    );

                    app.setApplicationStatus(
                        rs.getString("application_status")
                    );

                    applications.add(app);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return applications;
    }

    // Get interviews belonging to a particular student
    public List<InterviewSchedule> getInterviewsByUserId(int userId) {

        List<InterviewSchedule> interviews = new ArrayList<>();

        String sql = """
            SELECT i.*, u.full_name, s.enrollment_number,
                   j.job_title, c.company_name
            FROM interview_schedules i
            JOIN applications a ON i.application_id = a.application_id
            JOIN students s ON a.student_id = s.student_id
            JOIN users u ON s.user_id = u.user_id
            JOIN jobs j ON a.job_id = j.job_id
            JOIN companies c ON j.company_id = c.company_id
            WHERE s.user_id = ?
            ORDER BY i.interview_date ASC, i.interview_time ASC
            """;

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return interviews;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {
                        interviews.add(mapInterview(rs));
                    }
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return interviews;
    }

    // Convert database row into InterviewSchedule object
    private InterviewSchedule mapInterview(ResultSet rs)
            throws SQLException {

        InterviewSchedule interview = new InterviewSchedule();

        interview.setInterviewId(
            rs.getInt("interview_id")
        );

        interview.setApplicationId(
            rs.getInt("application_id")
        );

        interview.setStudentName(
            rs.getString("full_name")
        );

        interview.setEnrollmentNumber(
            rs.getString("enrollment_number")
        );

        interview.setJobTitle(
            rs.getString("job_title")
        );

        interview.setCompanyName(
            rs.getString("company_name")
        );

        interview.setInterviewRound(
            rs.getString("interview_round")
        );

        interview.setInterviewDate(
            rs.getDate("interview_date")
        );

        interview.setInterviewTime(
            rs.getTime("interview_time")
        );

        interview.setInterviewMode(
            rs.getString("interview_mode")
        );

        interview.setVenueOrLink(
            rs.getString("venue_or_link")
        );

        interview.setInterviewerName(
            rs.getString("interviewer_name")
        );

        interview.setInterviewStatus(
            rs.getString("interview_status")
        );

        interview.setRemarks(
            rs.getString("remarks")
        );

        interview.setInterviewResult(
            rs.getString("interview_result")
        );

        interview.setFeedback(
            rs.getString("feedback")
        );

        interview.setCreatedAt(
            rs.getTimestamp("created_at")
        );

        return interview;
    }
}
