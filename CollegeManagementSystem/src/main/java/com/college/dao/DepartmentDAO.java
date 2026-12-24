
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.Department;
import com.college.util.DBConnection;

public class DepartmentDAO {

    // Add department
    public boolean addDepartment(Department department) {

        String sql = "INSERT INTO departments "
                   + "(department_name, department_code) VALUES (?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, department.getDepartmentName());
                ps.setString(2, department.getDepartmentCode());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // Get all departments
    public List<Department> getAllDepartments() {

        List<Department> departments = new ArrayList<>();

        String sql = "SELECT * FROM departments ORDER BY department_id";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return departments;
            }

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Department department = new Department(
                        rs.getInt("department_id"),
                        rs.getString("department_name"),
                        rs.getString("department_code")
                    );

                    departments.add(department);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return departments;
    }

    // Update department
    public boolean updateDepartment(Department department) {

        String sql = "UPDATE departments SET department_name = ?, "
                   + "department_code = ? WHERE department_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, department.getDepartmentName());
                ps.setString(2, department.getDepartmentCode());
                ps.setInt(3, department.getDepartmentId());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // Delete department
    public boolean deleteDepartment(int departmentId) {

        String sql = "DELETE FROM departments WHERE department_id = ?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, departmentId);

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
}
