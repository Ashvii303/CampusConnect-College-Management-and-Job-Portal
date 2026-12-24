
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.FeeStructure;
import com.college.util.DBConnection;

public class FeeStructureDAO {

    public boolean addFeeStructure(FeeStructure fee) {

        String sql = "INSERT INTO fee_structures "
                   + "(department_id, semester, academic_year, total_fee, description) "
                   + "VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, fee.getDepartmentId());
                ps.setInt(2, fee.getSemester());
                ps.setString(3, fee.getAcademicYear());
                ps.setDouble(4, fee.getTotalFee());
                ps.setString(5, fee.getDescription());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            System.out.println("Add fee structure error:");
            e.printStackTrace();
        }

        return false;
    }

    public List<FeeStructure> getAllFeeStructures() {

        List<FeeStructure> feeList = new ArrayList<>();

        String sql = "SELECT f.*, d.department_name "
                   + "FROM fee_structures f "
                   + "JOIN departments d "
                   + "ON f.department_id = d.department_id "
                   + "ORDER BY f.fee_structure_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return feeList;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    FeeStructure fee = new FeeStructure();

                    fee.setFeeStructureId(
                        rs.getInt("fee_structure_id")
                    );

                    fee.setDepartmentId(
                        rs.getInt("department_id")
                    );

                    fee.setDepartmentName(
                        rs.getString("department_name")
                    );

                    fee.setSemester(rs.getInt("semester"));

                    fee.setAcademicYear(
                        rs.getString("academic_year")
                    );

                    fee.setTotalFee(rs.getDouble("total_fee"));

                    fee.setDescription(
                        rs.getString("description")
                    );

                    feeList.add(fee);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return feeList;
    }

    public boolean updateFeeStructure(FeeStructure fee) {

        String sql = "UPDATE fee_structures SET "
                   + "department_id=?, semester=?, academic_year=?, "
                   + "total_fee=?, description=? "
                   + "WHERE fee_structure_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, fee.getDepartmentId());
                ps.setInt(2, fee.getSemester());
                ps.setString(3, fee.getAcademicYear());
                ps.setDouble(4, fee.getTotalFee());
                ps.setString(5, fee.getDescription());
                ps.setInt(6, fee.getFeeStructureId());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            System.out.println("Update fee structure error:");
            e.printStackTrace();
        }

        return false;
    }

    public boolean deleteFeeStructure(int feeStructureId) {

        String sql = "DELETE FROM fee_structures "
                   + "WHERE fee_structure_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, feeStructureId);

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            System.out.println("Delete fee structure error:");
            e.printStackTrace();
        }

        return false;
    }
}
