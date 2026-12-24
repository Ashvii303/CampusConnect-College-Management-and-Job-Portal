
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import org.mindrot.jbcrypt.BCrypt;

import com.college.model.Company;
import com.college.util.DBConnection;

public class CompanyDAO {

    public boolean addCompany(Company company, String password) {

        String userSql =
                "INSERT INTO users (full_name, email, password_hash, role) "
                + "VALUES (?, ?, ?, 'RECRUITER')";

        String companySql =
                "INSERT INTO companies "
                + "(user_id, company_name, industry, website, location, description) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            con.setAutoCommit(false);

            try {
                int userId;

                String hashedPassword = BCrypt.hashpw(
                        password,
                        BCrypt.gensalt()
                );

                try (PreparedStatement ps = con.prepareStatement(
                        userSql,
                        PreparedStatement.RETURN_GENERATED_KEYS)) {

                    ps.setString(1, company.getCompanyName());
                    ps.setString(2, company.getEmail());
                    ps.setString(3, hashedPassword);

                    ps.executeUpdate();

                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            con.rollback();
                            return false;
                        }

                        userId = rs.getInt(1);
                    }
                }

                try (PreparedStatement ps = con.prepareStatement(companySql)) {

                    ps.setInt(1, userId);
                    ps.setString(2, company.getCompanyName());
                    ps.setString(3, company.getIndustry());
                    ps.setString(4, company.getWebsite());
                    ps.setString(5, company.getLocation());
                    ps.setString(6, company.getDescription());

                    ps.executeUpdate();
                }

                con.commit();
                return true;

            } catch (SQLException | RuntimeException e) {
                con.rollback();
                e.printStackTrace();
                return false;
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Company> getAllCompanies() {

        List<Company> companies = new ArrayList<>();

        String sql =
                "SELECT c.*, u.email FROM companies c "
                + "JOIN users u ON c.user_id = u.user_id "
                + "ORDER BY c.company_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return companies;
            }

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Company company = new Company();

                    company.setCompanyId(rs.getInt("company_id"));
                    company.setUserId(rs.getInt("user_id"));
                    company.setCompanyName(rs.getString("company_name"));
                    company.setEmail(rs.getString("email"));
                    company.setIndustry(rs.getString("industry"));
                    company.setWebsite(rs.getString("website"));
                    company.setLocation(rs.getString("location"));
                    company.setDescription(rs.getString("description"));

                    companies.add(company);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return companies;
    }

    public boolean updateCompany(Company company) {

        String sql =
                "UPDATE companies SET company_name=?, industry=?, "
                + "website=?, location=?, description=? "
                + "WHERE company_id=?";

        String userSql =
                "UPDATE users SET full_name=? WHERE user_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            con.setAutoCommit(false);

            try {

                try (PreparedStatement ps = con.prepareStatement(sql)) {

                    ps.setString(1, company.getCompanyName());
                    ps.setString(2, company.getIndustry());
                    ps.setString(3, company.getWebsite());
                    ps.setString(4, company.getLocation());
                    ps.setString(5, company.getDescription());
                    ps.setInt(6, company.getCompanyId());

                    if (ps.executeUpdate() == 0) {
                        con.rollback();
                        return false;
                    }
                }

                try (PreparedStatement ps = con.prepareStatement(userSql)) {

                    ps.setString(1, company.getCompanyName());
                    ps.setInt(2, company.getUserId());
                    ps.executeUpdate();
                }

                con.commit();
                return true;

            } catch (SQLException e) {
                con.rollback();
                e.printStackTrace();
                return false;
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteCompany(int companyId) {

        String findUserSql =
                "SELECT user_id FROM companies WHERE company_id=?";

        String deleteCompanySql =
                "DELETE FROM companies WHERE company_id=?";

        String deleteUserSql =
                "DELETE FROM users WHERE user_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) {
                return false;
            }

            con.setAutoCommit(false);

            try {

                int userId;

                try (PreparedStatement ps =
                        con.prepareStatement(findUserSql)) {

                    ps.setInt(1, companyId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            con.rollback();
                            return false;
                        }

                        userId = rs.getInt("user_id");
                    }
                }

                try (PreparedStatement ps =
                        con.prepareStatement(deleteCompanySql)) {

                    ps.setInt(1, companyId);

                    if (ps.executeUpdate() == 0) {
                        con.rollback();
                        return false;
                    }
                }

                try (PreparedStatement ps =
                        con.prepareStatement(deleteUserSql)) {

                    ps.setInt(1, userId);
                    ps.executeUpdate();
                }

                con.commit();
                return true;

            } catch (SQLException e) {
                con.rollback();
                e.printStackTrace();
                return false;
            }

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
