
package com.college.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import org.mindrot.jbcrypt.BCrypt;

public class AdminSetup {

    public static void main(String[] args) {

        String name = "System Administrator";
        String email = "admin@college.com";
        String password = "Admin@123";

        String checkSql = "SELECT user_id FROM users WHERE email = ?";
        String insertSql = "INSERT INTO users (full_name, email, password_hash, role, status) VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                System.out.println("Database connection failed!");
                return;
            }

            try (PreparedStatement check = con.prepareStatement(checkSql)) {

                check.setString(1, email);

                try (ResultSet rs = check.executeQuery()) {
                    if (rs.next()) {
                        System.out.println("Admin account already exists!");
                        return;
                    }
                }
            }

            String hashedPassword = BCrypt.hashpw(
                password, BCrypt.gensalt(12)
            );

            try (PreparedStatement ps = con.prepareStatement(insertSql)) {

                ps.setString(1, name);
                ps.setString(2, email);
                ps.setString(3, hashedPassword);
                ps.setString(4, "ADMIN");
                ps.setString(5, "ACTIVE");

                ps.executeUpdate();

                System.out.println("Admin account created successfully!");
                System.out.println("Email: " + email);
                System.out.println("Password: " + password);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
