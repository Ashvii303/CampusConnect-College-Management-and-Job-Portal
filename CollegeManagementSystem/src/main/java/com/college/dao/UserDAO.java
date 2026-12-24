
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import org.mindrot.jbcrypt.BCrypt;

import com.college.model.User;
import com.college.util.DBConnection;

public class UserDAO {

    public User authenticate(String email, String password, String role) {

        String sql = "SELECT * FROM users WHERE email = ? "
                   + "AND role = ? AND status = 'ACTIVE'";

        Connection con = DBConnection.getConnection();

        if (con == null) {
            System.out.println("ERROR: Database connection is NULL!");
            return null;
        }

        try (Connection connection = con;
             PreparedStatement ps = connection.prepareStatement(sql)) {

            ps.setString(1, email);
            ps.setString(2, role);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    String hashedPassword = rs.getString("password_hash");

                    if (BCrypt.checkpw(password, hashedPassword)) {

                        return new User(
                            rs.getInt("user_id"),
                            rs.getString("full_name"),
                            rs.getString("email"),
                            rs.getString("role")
                        );
                    }
                }
            }

        } catch (Exception e) {
            System.out.println("Login authentication error:");
            e.printStackTrace();
        }

        return null;
    }
}
