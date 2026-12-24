
package com.college.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.college.model.Course;
import com.college.util.DBConnection;

public class CourseDAO {

    // Add Course
    public boolean addCourse(Course course) {
        String sql = "INSERT INTO courses "
                + "(course_name, course_code, department_id, semester, credits, description) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, course.getCourseName());
                ps.setString(2, course.getCourseCode());
                ps.setInt(3, course.getDepartmentId());
                ps.setInt(4, course.getSemester());
                ps.setInt(5, course.getCredits());
                ps.setString(6, course.getDescription());

                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // View All Courses - Admin
    public List<Course> getAllCourses() {
        List<Course> courses = new ArrayList<>();

        String sql = "SELECT c.*, d.department_name "
                + "FROM courses c "
                + "JOIN departments d ON c.department_id = d.department_id "
                + "ORDER BY c.course_id DESC";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return courses;

            try (PreparedStatement ps = con.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    Course course = mapCourse(rs);
                    courses.add(course);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return courses;
    }

    // View Only Assigned Courses - Faculty
    public List<Course> getCoursesByFacultyUserId(int userId) {
        List<Course> courses = new ArrayList<>();

        String sql = "SELECT c.*, d.department_name "
                + "FROM faculty_courses fc "
                + "JOIN faculty f ON fc.faculty_id = f.faculty_id "
                + "JOIN courses c ON fc.course_id = c.course_id "
                + "JOIN departments d ON c.department_id = d.department_id "
                + "WHERE f.user_id = ? "
                + "ORDER BY c.course_name";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return courses;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, userId);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        courses.add(mapCourse(rs));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return courses;
    }

    // Update Course
    public boolean updateCourse(Course course) {
        String sql = "UPDATE courses SET course_name=?, course_code=?, "
                + "department_id=?, semester=?, credits=?, description=? "
                + "WHERE course_id=?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, course.getCourseName());
                ps.setString(2, course.getCourseCode());
                ps.setInt(3, course.getDepartmentId());
                ps.setInt(4, course.getSemester());
                ps.setInt(5, course.getCredits());
                ps.setString(6, course.getDescription());
                ps.setInt(7, course.getCourseId());

                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Delete Course
    public boolean deleteCourse(int courseId) {
        String sql = "DELETE FROM courses WHERE course_id=?";

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) return false;

            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, courseId);
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Common Course Mapping
    private Course mapCourse(ResultSet rs) throws Exception {
        Course course = new Course();

        course.setCourseId(rs.getInt("course_id"));
        course.setCourseName(rs.getString("course_name"));
        course.setCourseCode(rs.getString("course_code"));
        course.setDepartmentId(rs.getInt("department_id"));
        course.setDepartmentName(rs.getString("department_name"));
        course.setSemester(rs.getInt("semester"));
        course.setCredits(rs.getInt("credits"));
        course.setDescription(rs.getString("description"));

        return course;
    }
}
