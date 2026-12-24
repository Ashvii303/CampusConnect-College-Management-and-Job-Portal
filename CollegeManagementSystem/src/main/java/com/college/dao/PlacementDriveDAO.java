
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.PlacementDrive;
import com.college.util.DBConnection;

public class PlacementDriveDAO {

    public boolean addDrive(PlacementDrive drive) {

        String sql = "INSERT INTO placement_drives "
                + "(company_id, drive_name, job_id, drive_date, "
                + "registration_deadline, venue, description, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, drive.getCompanyId());
                ps.setString(2, drive.getDriveName());

                if (drive.getJobId() > 0) {
                    ps.setInt(3, drive.getJobId());
                } else {
                    ps.setNull(3, java.sql.Types.INTEGER);
                }

                ps.setDate(4, drive.getDriveDate());
                ps.setDate(5, drive.getRegistrationDeadline());
                ps.setString(6, drive.getVenue());
                ps.setString(7, drive.getDescription());
                ps.setString(8, drive.getStatus());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public List<PlacementDrive> getAllDrives() {

        List<PlacementDrive> drives = new ArrayList<>();

        String sql = "SELECT d.*, c.company_name, j.job_title "
                + "FROM placement_drives d "
                + "JOIN companies c ON d.company_id = c.company_id "
                + "LEFT JOIN jobs j ON d.job_id = j.job_id "
                + "ORDER BY d.drive_id DESC";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return drives;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    PlacementDrive drive = new PlacementDrive();

                    drive.setDriveId(rs.getInt("drive_id"));
                    drive.setCompanyId(rs.getInt("company_id"));
                    drive.setCompanyName(rs.getString("company_name"));
                    drive.setDriveName(rs.getString("drive_name"));

                    drive.setJobId(rs.getInt("job_id"));
                    drive.setJobTitle(rs.getString("job_title"));

                    drive.setDriveDate(rs.getDate("drive_date"));
                    drive.setRegistrationDeadline(
                            rs.getDate("registration_deadline"));

                    drive.setVenue(rs.getString("venue"));
                    drive.setDescription(rs.getString("description"));
                    drive.setStatus(rs.getString("status"));

                    drives.add(drive);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return drives;
    }

    public boolean updateDrive(PlacementDrive drive) {

        String sql = "UPDATE placement_drives SET "
                + "company_id=?, drive_name=?, job_id=?, "
                + "drive_date=?, registration_deadline=?, "
                + "venue=?, description=?, status=? "
                + "WHERE drive_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, drive.getCompanyId());
                ps.setString(2, drive.getDriveName());

                if (drive.getJobId() > 0) {
                    ps.setInt(3, drive.getJobId());
                } else {
                    ps.setNull(3, java.sql.Types.INTEGER);
                }

                ps.setDate(4, drive.getDriveDate());
                ps.setDate(5, drive.getRegistrationDeadline());
                ps.setString(6, drive.getVenue());
                ps.setString(7, drive.getDescription());
                ps.setString(8, drive.getStatus());
                ps.setInt(9, drive.getDriveId());

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    public boolean deleteDrive(int driveId) {

        String sql = "DELETE FROM placement_drives WHERE drive_id=?";

        try (Connection con = DBConnection.getConnection()) {

            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, driveId);

                return ps.executeUpdate() > 0;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }
}
