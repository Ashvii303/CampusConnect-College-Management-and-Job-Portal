package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.Exam;
import com.college.util.DBConnection;

public class ExamDAO {

    public boolean addExam(Exam exam) {

        String sql = "INSERT INTO exams "
                   + "(exam_name, course_id, semester, exam_date, total_marks) "
                   + "VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, exam.getExamName());
                ps.setInt(2, exam.getCourseId());
                ps.setInt(3, exam.getSemester());
                ps.setDate(4, exam.getExamDate());
                ps.setDouble(5, exam.getTotalMarks());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public List<Exam> getAllExams() {

        List<Exam> exams = new ArrayList<>();

        String sql = "SELECT e.*, c.course_name "
                   + "FROM exams e "
                   + "JOIN courses c ON e.course_id = c.course_id "
                   + "ORDER BY e.exam_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return exams;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Exam exam = new Exam();

                    exam.setExamId(rs.getInt("exam_id"));
                    exam.setExamName(rs.getString("exam_name"));
                    exam.setCourseId(rs.getInt("course_id"));
                    exam.setCourseName(rs.getString("course_name"));
                    exam.setSemester(rs.getInt("semester"));
                    exam.setExamDate(rs.getDate("exam_date"));
                    exam.setTotalMarks(rs.getDouble("total_marks"));

                    exams.add(exam);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return exams;
    }

    public boolean updateExam(Exam exam) {

        String sql = "UPDATE exams SET exam_name=?, course_id=?, "
                   + "semester=?, exam_date=?, total_marks=? "
                   + "WHERE exam_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, exam.getExamName());
                ps.setInt(2, exam.getCourseId());
                ps.setInt(3, exam.getSemester());
                ps.setDate(4, exam.getExamDate());
                ps.setDouble(5, exam.getTotalMarks());
                ps.setInt(6, exam.getExamId());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean deleteExam(int examId) {

        String sql = "DELETE FROM exams WHERE exam_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, examId);

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
}