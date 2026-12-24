package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.ExamResult;
import com.college.util.DBConnection;

public class ExamResultDAO {

    public boolean addResult(ExamResult result) {

        String sql = "INSERT INTO exam_results "
                   + "(exam_id, student_id, obtained_marks, remarks) "
                   + "VALUES (?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, result.getExamId());
                ps.setInt(2, result.getStudentId());
                ps.setDouble(3, result.getObtainedMarks());
                ps.setString(4, result.getRemarks());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public List<ExamResult> getAllResults() {

        List<ExamResult> results = new ArrayList<>();

        String sql = "SELECT r.*, e.exam_name, e.total_marks, "
                   + "u.full_name, s.enrollment_number "
                   + "FROM exam_results r "
                   + "JOIN exams e ON r.exam_id = e.exam_id "
                   + "JOIN students s ON r.student_id = s.student_id "
                   + "JOIN users u ON s.user_id = u.user_id "
                   + "ORDER BY r.result_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return results;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    ExamResult result = new ExamResult();

                    result.setResultId(rs.getInt("result_id"));
                    result.setExamId(rs.getInt("exam_id"));
                    result.setExamName(rs.getString("exam_name"));
                    result.setStudentId(rs.getInt("student_id"));
                    result.setStudentName(rs.getString("full_name"));
                    result.setEnrollmentNumber(
                        rs.getString("enrollment_number")
                    );
                    result.setObtainedMarks(
                        rs.getDouble("obtained_marks")
                    );
                    result.setTotalMarks(rs.getDouble("total_marks"));
                    result.setRemarks(rs.getString("remarks"));

                    results.add(result);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return results;
    }

    public boolean updateResult(ExamResult result) {

        String sql = "UPDATE exam_results "
                   + "SET exam_id=?, student_id=?, obtained_marks=?, remarks=? "
                   + "WHERE result_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, result.getExamId());
                ps.setInt(2, result.getStudentId());
                ps.setDouble(3, result.getObtainedMarks());
                ps.setString(4, result.getRemarks());
                ps.setInt(5, result.getResultId());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean deleteResult(int resultId) {

        String sql = "DELETE FROM exam_results WHERE result_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, resultId);

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // FACULTY: Get results only for exams of assigned courses
    public List<ExamResult> getResultsByFacultyUserId(int userId) {

        List<ExamResult> results = new ArrayList<>();

        String sql = "SELECT r.*, e.exam_name, e.total_marks, "
                + "u.full_name, s.enrollment_number "
                + "FROM exam_results r "
                + "JOIN exams e ON r.exam_id = e.exam_id "
                + "JOIN students s ON r.student_id = s.student_id "
                + "JOIN users u ON s.user_id = u.user_id "
                + "JOIN faculty_courses fc ON e.course_id = fc.course_id "
                + "JOIN faculty f ON fc.faculty_id = f.faculty_id "
                + "WHERE f.user_id = ? "
                + "ORDER BY r.result_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return results;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        ExamResult result = new ExamResult();

                        result.setResultId(rs.getInt("result_id"));
                        result.setExamId(rs.getInt("exam_id"));
                        result.setExamName(rs.getString("exam_name"));
                        result.setStudentId(rs.getInt("student_id"));
                        result.setStudentName(rs.getString("full_name"));

                        result.setEnrollmentNumber(
                                rs.getString("enrollment_number"));

                        result.setObtainedMarks(
                                rs.getDouble("obtained_marks"));

                        result.setTotalMarks(
                                rs.getDouble("total_marks"));

                        result.setRemarks(rs.getString("remarks"));

                        results.add(result);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return results;
    }
    public List<ExamResult> getResultsByUserId(int userId) {
        List<ExamResult> results = new ArrayList<>();

        String sql = "SELECT r.*, e.exam_name, e.total_marks, "
                + "u.full_name, s.enrollment_number "
                + "FROM exam_results r "
                + "JOIN exams e ON r.exam_id = e.exam_id "
                + "JOIN students s ON r.student_id = s.student_id "
                + "JOIN users u ON s.user_id = u.user_id "
                + "WHERE s.user_id = ? "
                + "ORDER BY r.result_id DESC";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return results;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ExamResult result = new ExamResult();

                        result.setResultId(rs.getInt("result_id"));
                        result.setExamId(rs.getInt("exam_id"));
                        result.setExamName(rs.getString("exam_name"));
                        result.setStudentId(rs.getInt("student_id"));
                        result.setStudentName(rs.getString("full_name"));
                        result.setEnrollmentNumber(rs.getString("enrollment_number"));
                        result.setObtainedMarks(rs.getDouble("obtained_marks"));
                        result.setTotalMarks(rs.getDouble("total_marks"));
                        result.setRemarks(rs.getString("remarks"));

                        results.add(result);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return results;
    }
}