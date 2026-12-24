
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.FeePayment;
import com.college.util.DBConnection;

public class FeePaymentDAO {

    public boolean addPayment(FeePayment payment) {

        String insertSql = "INSERT INTO fee_payments "
                + "(student_fee_id, amount, payment_date, "
                + "payment_method, transaction_reference) "
                + "VALUES (?, ?, ?, ?, ?)";

        String updateSql = "UPDATE student_fees SET "
                + "paid_amount = paid_amount + ?, "
                + "payment_status = CASE "
                + "WHEN paid_amount + ? >= total_amount THEN 'PAID' "
                + "WHEN paid_amount + ? > 0 THEN 'PARTIAL' "
                + "ELSE 'PENDING' END "
                + "WHERE student_fee_id = ? "
                + "AND paid_amount + ? <= total_amount";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            con.setAutoCommit(false);

            try {
                // Update the student fee balance first.
                try (PreparedStatement ps = con.prepareStatement(updateSql)) {

                    ps.setDouble(1, payment.getAmount());
                    ps.setDouble(2, payment.getAmount());
                    ps.setDouble(3, payment.getAmount());
                    ps.setInt(4, payment.getStudentFeeId());
                    ps.setDouble(5, payment.getAmount());

                    if (ps.executeUpdate() == 0) {
                        con.rollback();
                        return false;
                    }
                }

                // Insert payment history.
                try (PreparedStatement ps = con.prepareStatement(insertSql)) {

                    ps.setInt(1, payment.getStudentFeeId());
                    ps.setDouble(2, payment.getAmount());
                    ps.setDate(3, payment.getPaymentDate());
                    ps.setString(4, payment.getPaymentMethod());
                    ps.setString(5, payment.getTransactionReference());

                    ps.executeUpdate();
                }

                con.commit();
                return true;

            } catch (Exception e) {
                con.rollback();
                throw e;

            } finally {
                con.setAutoCommit(true);
            }

        } catch (Exception e) {
            System.out.println("Add payment error:");
            e.printStackTrace();
        }

        return false;
    }

    public List<FeePayment> getAllPayments() {

        List<FeePayment> paymentList = new ArrayList<>();

        String sql = "SELECT fp.*, sf.student_id, "
                + "u.full_name, s.enrollment_number "
                + "FROM fee_payments fp "
                + "JOIN student_fees sf "
                + "ON fp.student_fee_id = sf.student_fee_id "
                + "JOIN students s ON sf.student_id = s.student_id "
                + "JOIN users u ON s.user_id = u.user_id "
                + "ORDER BY fp.payment_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return paymentList;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    FeePayment payment = new FeePayment();

                    payment.setPaymentId(rs.getInt("payment_id"));
                    payment.setStudentFeeId(
                            rs.getInt("student_fee_id"));
                    payment.setStudentId(rs.getInt("student_id"));
                    payment.setStudentName(rs.getString("full_name"));
                    payment.setEnrollmentNumber(
                            rs.getString("enrollment_number"));
                    payment.setAmount(rs.getDouble("amount"));
                    payment.setPaymentDate(rs.getDate("payment_date"));
                    payment.setPaymentMethod(
                            rs.getString("payment_method"));
                    payment.setTransactionReference(
                            rs.getString("transaction_reference"));

                    paymentList.add(payment);
                }
            }

        } catch (Exception e) {
            System.out.println("Get payments error:");
            e.printStackTrace();
        }

        return paymentList;
    }
}
