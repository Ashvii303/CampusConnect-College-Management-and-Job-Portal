
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.StudentFee;
import com.college.util.DBConnection;

public class StudentFeeDAO {

    public boolean assignFee(StudentFee fee) {

        String sql = "INSERT INTO student_fees "
                   + "(student_id, fee_structure_id, total_amount, "
                   + "paid_amount, payment_status, due_date) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, fee.getStudentId());
                ps.setInt(2, fee.getFeeStructureId());
                ps.setDouble(3, fee.getTotalAmount());
                ps.setDouble(4, fee.getPaidAmount());
                ps.setString(5, fee.getPaymentStatus());

                if (fee.getDueDate() != null) {
                    ps.setDate(6, fee.getDueDate());
                } else {
                    ps.setNull(6, java.sql.Types.DATE);
                }

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            System.out.println("Assign fee error:");
            e.printStackTrace();
        }

        return false;
    }

    public List<StudentFee> getAllStudentFees() {

        List<StudentFee> feeList = new ArrayList<>();

        String sql = "SELECT sf.*, u.full_name, s.enrollment_number, "
                   + "fs.academic_year, fs.semester "
                   + "FROM student_fees sf "
                   + "JOIN students s ON sf.student_id = s.student_id "
                   + "JOIN users u ON s.user_id = u.user_id "
                   + "JOIN fee_structures fs "
                   + "ON sf.fee_structure_id = fs.fee_structure_id "
                   + "ORDER BY sf.student_fee_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return feeList;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    StudentFee fee = new StudentFee();

                    fee.setStudentFeeId(
                        rs.getInt("student_fee_id")
                    );

                    fee.setStudentId(rs.getInt("student_id"));

                    fee.setStudentName(
                        rs.getString("full_name")
                    );

                    fee.setEnrollmentNumber(
                        rs.getString("enrollment_number")
                    );

                    fee.setFeeStructureId(
                        rs.getInt("fee_structure_id")
                    );

                    fee.setAcademicYear(
                        rs.getString("academic_year")
                    );

                    fee.setSemester(rs.getInt("semester"));

                    fee.setTotalAmount(
                        rs.getDouble("total_amount")
                    );

                    fee.setPaidAmount(
                        rs.getDouble("paid_amount")
                    );

                    fee.setPendingAmount(
                        fee.getTotalAmount() - fee.getPaidAmount()
                    );

                    fee.setPaymentStatus(
                        rs.getString("payment_status")
                    );

                    fee.setDueDate(rs.getDate("due_date"));

                    feeList.add(fee);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return feeList;
    }

    public boolean updateStudentFee(StudentFee fee) {

        String sql = "UPDATE student_fees SET "
                   + "student_id=?, fee_structure_id=?, "
                   + "total_amount=?, due_date=? "
                   + "WHERE student_fee_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, fee.getStudentId());
                ps.setInt(2, fee.getFeeStructureId());
                ps.setDouble(3, fee.getTotalAmount());

                if (fee.getDueDate() != null) {
                    ps.setDate(4, fee.getDueDate());
                } else {
                    ps.setNull(4, java.sql.Types.DATE);
                }

                ps.setInt(5, fee.getStudentFeeId());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            System.out.println("Update student fee error:");
            e.printStackTrace();
        }

        return false;
    }

    public boolean deleteStudentFee(int studentFeeId) {

        String sql = "DELETE FROM student_fees "
                   + "WHERE student_fee_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, studentFeeId);

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            System.out.println("Delete student fee error:");
            e.printStackTrace();
        }

        return false;
    }
}
