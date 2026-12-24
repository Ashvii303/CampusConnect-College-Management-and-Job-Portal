
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.Attendance;
import com.college.util.DBConnection;

public class AttendanceDAO {

    // ADMIN: Mark Attendance
    public boolean addAttendance(Attendance attendance) {
        String sql = "INSERT INTO attendance "
                + "(student_id, course_id, attendance_date, attendance_status, remarks) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, attendance.getStudentId());
                ps.setInt(2, attendance.getCourseId());
                ps.setDate(3, attendance.getAttendanceDate());
                ps.setString(4, attendance.getAttendanceStatus());
                ps.setString(5, attendance.getRemarks());

                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ADMIN: View All Attendance
    public List<Attendance> getAllAttendance() {
        List<Attendance> records = new ArrayList<>();

        String sql = "SELECT a.*, u.full_name, s.enrollment_number, c.course_name "
                + "FROM attendance a "
                + "JOIN students s ON a.student_id = s.student_id "
                + "JOIN users u ON s.user_id = u.user_id "
                + "JOIN courses c ON a.course_id = c.course_id "
                + "ORDER BY a.attendance_date DESC, a.attendance_id DESC";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return records;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    records.add(mapAttendance(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return records;
    }

    // ADMIN: Update Attendance
    public boolean updateAttendance(Attendance attendance) {
        String sql = "UPDATE attendance SET student_id=?, course_id=?, "
                + "attendance_date=?, attendance_status=?, remarks=? "
                + "WHERE attendance_id=?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, attendance.getStudentId());
                ps.setInt(2, attendance.getCourseId());
                ps.setDate(3, attendance.getAttendanceDate());
                ps.setString(4, attendance.getAttendanceStatus());
                ps.setString(5, attendance.getRemarks());
                ps.setInt(6, attendance.getAttendanceId());

                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ADMIN: Delete Attendance
    public boolean deleteAttendance(int attendanceId) {
        String sql = "DELETE FROM attendance WHERE attendance_id=?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, attendanceId);
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // STUDENT: View Own Attendance
    public List<Attendance> getAttendanceByUserId(int userId) {
        List<Attendance> records = new ArrayList<>();

        String sql = "SELECT a.*, c.course_name "
                + "FROM attendance a "
                + "JOIN students s ON a.student_id = s.student_id "
                + "JOIN courses c ON a.course_id = c.course_id "
                + "WHERE s.user_id = ? "
                + "ORDER BY a.attendance_date DESC";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return records;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Attendance a = new Attendance();
                        a.setAttendanceId(rs.getInt("attendance_id"));
                        a.setStudentId(rs.getInt("student_id"));
                        a.setCourseId(rs.getInt("course_id"));
                        a.setCourseName(rs.getString("course_name"));
                        a.setAttendanceDate(rs.getDate("attendance_date"));
                        a.setAttendanceStatus(rs.getString("attendance_status"));
                        a.setRemarks(rs.getString("remarks"));
                        records.add(a);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return records;
    }

    // FACULTY: Check whether a course is assigned to this faculty
    public boolean isCourseAssignedToFaculty(int userId, int courseId) {
        String sql = "SELECT 1 FROM faculty_courses fc "
                + "JOIN faculty f ON fc.faculty_id = f.faculty_id "
                + "WHERE f.user_id = ? AND fc.course_id = ?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);
                ps.setInt(2, courseId);

                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // FACULTY: View attendance only for assigned courses
    public List<Attendance> getAttendanceByFacultyUserId(int userId) {
        List<Attendance> records = new ArrayList<>();

        String sql = "SELECT a.*, u.full_name, s.enrollment_number, c.course_name "
                + "FROM attendance a "
                + "JOIN students s ON a.student_id = s.student_id "
                + "JOIN users u ON s.user_id = u.user_id "
                + "JOIN courses c ON a.course_id = c.course_id "
                + "JOIN faculty_courses fc ON c.course_id = fc.course_id "
                + "JOIN faculty f ON fc.faculty_id = f.faculty_id "
                + "WHERE f.user_id = ? "
                + "ORDER BY a.attendance_date DESC, a.attendance_id DESC";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return records;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        records.add(mapAttendance(rs));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return records;
    }

    // FACULTY: Add attendance only for assigned course and matching department/semester
    public boolean addAttendanceByFaculty(int userId, Attendance attendance) {
        String sql = "INSERT INTO attendance "
                + "(student_id, course_id, attendance_date, attendance_status, remarks) "
                + "SELECT s.student_id, c.course_id, ?, ?, ? "
                + "FROM students s "
                + "JOIN courses c ON c.course_id = ? "
                + "WHERE s.student_id = ? "
                + "AND s.department_id = c.department_id "
                + "AND s.semester = c.semester "
                + "AND EXISTS ("
                + "SELECT 1 FROM faculty f "
                + "JOIN faculty_courses fc ON f.faculty_id = fc.faculty_id "
                + "WHERE f.user_id = ? AND fc.course_id = c.course_id)";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setDate(1, attendance.getAttendanceDate());
                ps.setString(2, attendance.getAttendanceStatus());
                ps.setString(3, attendance.getRemarks());
                ps.setInt(4, attendance.getCourseId());
                ps.setInt(5, attendance.getStudentId());
                ps.setInt(6, userId);

                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // FACULTY: Update only attendance belonging to assigned courses
    public boolean updateAttendanceByFaculty(int userId, Attendance attendance) {
        String sql = "UPDATE attendance a "
                + "JOIN faculty_courses fc ON a.course_id = fc.course_id "
                + "JOIN faculty f ON fc.faculty_id = f.faculty_id "
                + "JOIN students s ON a.student_id = s.student_id "
                + "JOIN courses c ON a.course_id = c.course_id "
                + "SET a.attendance_status = ?, a.remarks = ? "
                + "WHERE a.attendance_id = ? "
                + "AND f.user_id = ? "
                + "AND s.department_id = c.department_id "
                + "AND s.semester = c.semester";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, attendance.getAttendanceStatus());
                ps.setString(2, attendance.getRemarks());
                ps.setInt(3, attendance.getAttendanceId());
                ps.setInt(4, userId);

                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // FACULTY: Delete only attendance belonging to assigned courses
    public boolean deleteAttendanceByFaculty(int userId, int attendanceId) {
        String sql = "DELETE a FROM attendance a "
                + "JOIN faculty_courses fc ON a.course_id = fc.course_id "
                + "JOIN faculty f ON fc.faculty_id = f.faculty_id "
                + "WHERE a.attendance_id = ? AND f.user_id = ?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, attendanceId);
                ps.setInt(2, userId);

                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Common Attendance Mapping
    private Attendance mapAttendance(ResultSet rs) throws Exception {
        Attendance a = new Attendance();

        a.setAttendanceId(rs.getInt("attendance_id"));
        a.setStudentId(rs.getInt("student_id"));
        a.setStudentName(rs.getString("full_name"));
        a.setEnrollmentNumber(rs.getString("enrollment_number"));
        a.setCourseId(rs.getInt("course_id"));
        a.setCourseName(rs.getString("course_name"));
        a.setAttendanceDate(rs.getDate("attendance_date"));
        a.setAttendanceStatus(rs.getString("attendance_status"));
        a.setRemarks(rs.getString("remarks"));

        return a;
    }
}
