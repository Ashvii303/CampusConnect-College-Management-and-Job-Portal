
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Date;
import java.util.ArrayList;
import java.util.List;

import org.mindrot.jbcrypt.BCrypt;

import com.college.model.Student;
import com.college.util.DBConnection;

public class StudentDAO {

    // ADD STUDENT
    public boolean addStudent(Student student, String password) {

        String userSql = "INSERT INTO users "
                + "(full_name, email, password_hash, role) "
                + "VALUES (?, ?, ?, 'STUDENT')";

        String studentSql = "INSERT INTO students "
                + "(user_id, enrollment_number, department_id, "
                + "semester, admission_year, phone, date_of_birth, cgpa) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            con.setAutoCommit(false);

            try {
                int userId;

                try (PreparedStatement ps = con.prepareStatement(
                        userSql, PreparedStatement.RETURN_GENERATED_KEYS)) {

                    ps.setString(1, student.getFullName());
                    ps.setString(2, student.getEmail());
                    ps.setString(3, BCrypt.hashpw(
                            password, BCrypt.gensalt()));

                    ps.executeUpdate();

                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            throw new SQLException("User ID not generated");
                        }
                        userId = rs.getInt(1);
                    }
                }

                try (PreparedStatement ps = con.prepareStatement(studentSql)) {

                    ps.setInt(1, userId);
                    ps.setString(2, student.getEnrollmentNumber());
                    ps.setInt(3, student.getDepartmentId());
                    ps.setInt(4, student.getSemester());
                    ps.setInt(5, student.getAdmissionYear());
                    ps.setString(6, student.getPhone());

                    if (student.getDateOfBirth() == null
                            || student.getDateOfBirth().isBlank()) {
                        ps.setNull(7, java.sql.Types.DATE);
                    } else {
                        ps.setDate(7, Date.valueOf(
                                student.getDateOfBirth()));
                    }

                    ps.setDouble(8, student.getCgpa());

                    ps.executeUpdate();
                }

                con.commit();
                return true;

            } catch (Exception e) {
                con.rollback();
                e.printStackTrace();
                return false;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // VIEW ALL STUDENTS
    public List<Student> getAllStudents() {

        List<Student> students = new ArrayList<>();

        String sql = "SELECT s.*, u.full_name, u.email, "
                + "d.department_name "
                + "FROM students s "
                + "JOIN users u ON s.user_id = u.user_id "
                + "LEFT JOIN departments d "
                + "ON s.department_id = d.department_id "
                + "ORDER BY s.student_id";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return students;
            }

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Student student = new Student();

                    student.setStudentId(rs.getInt("student_id"));
                    student.setUserId(rs.getInt("user_id"));
                    student.setFullName(rs.getString("full_name"));
                    student.setEmail(rs.getString("email"));
                    student.setEnrollmentNumber(
                            rs.getString("enrollment_number"));
                    student.setDepartmentId(
                            rs.getInt("department_id"));
                    student.setDepartmentName(
                            rs.getString("department_name"));
                    student.setSemester(rs.getInt("semester"));
                    student.setAdmissionYear(
                            rs.getInt("admission_year"));
                    student.setPhone(rs.getString("phone"));

                    Date dob = rs.getDate("date_of_birth");

                    if (dob != null) {
                        student.setDateOfBirth(dob.toString());
                    }

                    student.setCgpa(rs.getDouble("cgpa"));

                    students.add(student);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return students;
    }

    // UPDATE STUDENT
    public boolean updateStudent(Student student) {

        String userSql = "UPDATE users SET full_name = ?, email = ? "
                + "WHERE user_id = ?";

        String studentSql = "UPDATE students SET "
                + "enrollment_number = ?, department_id = ?, "
                + "semester = ?, admission_year = ?, "
                + "phone = ?, date_of_birth = ?, cgpa = ? "
                + "WHERE student_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            con.setAutoCommit(false);

            try {
                try (PreparedStatement ps = con.prepareStatement(userSql)) {

                    ps.setString(1, student.getFullName());
                    ps.setString(2, student.getEmail());
                    ps.setInt(3, student.getUserId());

                    ps.executeUpdate();
                }

                try (PreparedStatement ps =
                        con.prepareStatement(studentSql)) {

                    ps.setString(1, student.getEnrollmentNumber());
                    ps.setInt(2, student.getDepartmentId());
                    ps.setInt(3, student.getSemester());
                    ps.setInt(4, student.getAdmissionYear());
                    ps.setString(5, student.getPhone());

                    if (student.getDateOfBirth() == null
                            || student.getDateOfBirth().isBlank()) {
                        ps.setNull(6, java.sql.Types.DATE);
                    } else {
                        ps.setDate(6, Date.valueOf(
                                student.getDateOfBirth()));
                    }

                    ps.setDouble(7, student.getCgpa());
                    ps.setInt(8, student.getStudentId());

                    ps.executeUpdate();
                }

                con.commit();
                return true;

            } catch (Exception e) {
                con.rollback();
                e.printStackTrace();
                return false;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // DELETE STUDENT
    public boolean deleteStudent(int studentId) {

        String findSql = "SELECT user_id FROM students "
                + "WHERE student_id = ?";

        String deleteStudentSql =
                "DELETE FROM students WHERE student_id = ?";

        String deleteUserSql =
                "DELETE FROM users WHERE user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            con.setAutoCommit(false);

            try {
                int userId;

                try (PreparedStatement ps = con.prepareStatement(findSql)) {
                    ps.setInt(1, studentId);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            con.rollback();
                            return false;
                        }
                        userId = rs.getInt("user_id");
                    }
                }

                try (PreparedStatement ps =
                        con.prepareStatement(deleteStudentSql)) {
                    ps.setInt(1, studentId);
                    ps.executeUpdate();
                }

                try (PreparedStatement ps =
                        con.prepareStatement(deleteUserSql)) {
                    ps.setInt(1, userId);
                    ps.executeUpdate();
                }

                con.commit();
                return true;

            } catch (Exception e) {
                con.rollback();
                e.printStackTrace();
                return false;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // GET STUDENT PROFILE USING USER ID
    public Student getStudentByUserId(int userId) {

        String sql = "SELECT s.*, u.full_name, u.email, " +
                     "d.department_name " +
                     "FROM students s " +
                     "JOIN users u ON s.user_id = u.user_id " +
                     "LEFT JOIN departments d ON s.department_id = d.department_id " +
                     "WHERE s.user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return null;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        Student student = new Student();

                        student.setStudentId(rs.getInt("student_id"));
                        student.setUserId(rs.getInt("user_id"));
                        student.setFullName(rs.getString("full_name"));
                        student.setEmail(rs.getString("email"));
                        student.setEnrollmentNumber(
                            rs.getString("enrollment_number"));
                        student.setDepartmentId(
                            rs.getInt("department_id"));
                        student.setDepartmentName(
                            rs.getString("department_name"));
                        student.setSemester(rs.getInt("semester"));
                        student.setAdmissionYear(
                            rs.getInt("admission_year"));
                        student.setPhone(rs.getString("phone"));

                        Date dob = rs.getDate("date_of_birth");

                        if (dob != null) {
                            student.setDateOfBirth(dob.toString());
                        }

                        student.setCgpa(rs.getDouble("cgpa"));

                        return student;
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
    }
    // FACULTY: Get students eligible for an assigned course
    public List<Student> getStudentsByFacultyCourse(int userId, int courseId) {

        List<Student> students = new ArrayList<>();

        String sql = "SELECT s.*, u.full_name, u.email, d.department_name "
                + "FROM students s "
                + "JOIN users u ON s.user_id = u.user_id "
                + "LEFT JOIN departments d ON s.department_id = d.department_id "
                + "JOIN courses c ON s.department_id = c.department_id "
                + "AND s.semester = c.semester "
                + "WHERE c.course_id = ? "
                + "AND EXISTS ("
                + "SELECT 1 FROM faculty f "
                + "JOIN faculty_courses fc ON f.faculty_id = fc.faculty_id "
                + "WHERE f.user_id = ? AND fc.course_id = c.course_id"
                + ") "
                + "ORDER BY s.student_id";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return students;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, courseId);
                ps.setInt(2, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Student student = new Student();

                        student.setStudentId(rs.getInt("student_id"));
                        student.setUserId(rs.getInt("user_id"));
                        student.setFullName(rs.getString("full_name"));
                        student.setEmail(rs.getString("email"));
                        student.setEnrollmentNumber(
                                rs.getString("enrollment_number"));
                        student.setDepartmentId(
                                rs.getInt("department_id"));
                        student.setDepartmentName(
                                rs.getString("department_name"));
                        student.setSemester(rs.getInt("semester"));
                        student.setAdmissionYear(
                                rs.getInt("admission_year"));
                        student.setPhone(rs.getString("phone"));

                        Date dob = rs.getDate("date_of_birth");

                        if (dob != null) {
                            student.setDateOfBirth(dob.toString());
                        }

                        student.setCgpa(rs.getDouble("cgpa"));

                        students.add(student);
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return students;
    }


    
}
