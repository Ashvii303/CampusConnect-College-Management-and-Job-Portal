
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import org.mindrot.jbcrypt.BCrypt;

import com.college.model.Faculty;
import com.college.util.DBConnection;

public class FacultyDAO {

    // ADD FACULTY
    public boolean addFaculty(Faculty faculty, String password) {

        String userSql = "INSERT INTO users "
                + "(full_name, email, password_hash, role) "
                + "VALUES (?, ?, ?, 'FACULTY')";

        String facultySql = "INSERT INTO faculty "
                + "(user_id, department_id, employee_id, phone, designation) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            con.setAutoCommit(false);

            try {
                int userId;

                try (PreparedStatement ps = con.prepareStatement(
                        userSql, PreparedStatement.RETURN_GENERATED_KEYS)) {

                    ps.setString(1, faculty.getFullName());
                    ps.setString(2, faculty.getEmail());
                    ps.setString(3, BCrypt.hashpw(
                            password, BCrypt.gensalt()));

                    ps.executeUpdate();

                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            throw new Exception("User ID not generated");
                        }
                        userId = rs.getInt(1);
                    }
                }

                try (PreparedStatement ps = con.prepareStatement(facultySql)) {

                    ps.setInt(1, userId);
                    ps.setInt(2, faculty.getDepartmentId());
                    ps.setString(3, faculty.getEmployeeId());
                    ps.setString(4, faculty.getPhone());
                    ps.setString(5, faculty.getDesignation());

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

    // VIEW ALL FACULTY
    public List<Faculty> getAllFaculty() {

        List<Faculty> facultyList = new ArrayList<>();

        String sql = "SELECT f.*, u.full_name, u.email, "
                + "d.department_name "
                + "FROM faculty f "
                + "JOIN users u ON f.user_id = u.user_id "
                + "LEFT JOIN departments d "
                + "ON f.department_id = d.department_id "
                + "ORDER BY f.faculty_id";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return facultyList;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Faculty f = new Faculty();

                    f.setFacultyId(rs.getInt("faculty_id"));
                    f.setUserId(rs.getInt("user_id"));
                    f.setFullName(rs.getString("full_name"));
                    f.setEmail(rs.getString("email"));
                    f.setEmployeeId(rs.getString("employee_id"));
                    f.setDepartmentId(rs.getInt("department_id"));
                    f.setDepartmentName(rs.getString("department_name"));
                    f.setPhone(rs.getString("phone"));
                    f.setDesignation(rs.getString("designation"));

                    facultyList.add(f);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return facultyList;
    }

    // UPDATE FACULTY
    public boolean updateFaculty(Faculty faculty) {

        String userSql = "UPDATE users SET full_name = ?, email = ? "
                + "WHERE user_id = ?";

        String facultySql = "UPDATE faculty SET department_id = ?, "
                + "employee_id = ?, phone = ?, designation = ? "
                + "WHERE faculty_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            con.setAutoCommit(false);

            try {
                try (PreparedStatement ps = con.prepareStatement(userSql)) {

                    ps.setString(1, faculty.getFullName());
                    ps.setString(2, faculty.getEmail());
                    ps.setInt(3, faculty.getUserId());

                    ps.executeUpdate();
                }

                try (PreparedStatement ps =
                        con.prepareStatement(facultySql)) {

                    ps.setInt(1, faculty.getDepartmentId());
                    ps.setString(2, faculty.getEmployeeId());
                    ps.setString(3, faculty.getPhone());
                    ps.setString(4, faculty.getDesignation());
                    ps.setInt(5, faculty.getFacultyId());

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

    // DELETE FACULTY
    public boolean deleteFaculty(int facultyId) {

        String findSql = "SELECT user_id FROM faculty WHERE faculty_id = ?";
        String deleteFacultySql = "DELETE FROM faculty WHERE faculty_id = ?";
        String deleteUserSql = "DELETE FROM users WHERE user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            con.setAutoCommit(false);

            try {
                int userId;

                try (PreparedStatement ps = con.prepareStatement(findSql)) {

                    ps.setInt(1, facultyId);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            con.rollback();
                            return false;
                        }

                        userId = rs.getInt("user_id");
                    }
                }

                try (PreparedStatement ps =
                        con.prepareStatement(deleteFacultySql)) {

                    ps.setInt(1, facultyId);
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

    // GET FACULTY PROFILE BY USER ID
    public Faculty getFacultyByUserId(int userId) {

        Faculty faculty = null;

        String sql = "SELECT f.*, u.full_name, u.email, "
                + "d.department_name "
                + "FROM faculty f "
                + "JOIN users u ON f.user_id = u.user_id "
                + "LEFT JOIN departments d "
                + "ON f.department_id = d.department_id "
                + "WHERE f.user_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return null;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        faculty = new Faculty();

                        faculty.setFacultyId(rs.getInt("faculty_id"));
                        faculty.setUserId(rs.getInt("user_id"));
                        faculty.setFullName(rs.getString("full_name"));
                        faculty.setEmail(rs.getString("email"));
                        faculty.setEmployeeId(rs.getString("employee_id"));
                        faculty.setDepartmentId(rs.getInt("department_id"));
                        faculty.setDepartmentName(
                            rs.getString("department_name")
                        );
                        faculty.setPhone(rs.getString("phone"));
                        faculty.setDesignation(rs.getString("designation"));
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return faculty;
    }

}
