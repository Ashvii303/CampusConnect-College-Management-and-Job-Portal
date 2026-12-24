
<%@ page import="java.util.List" %>
<%@ page import="com.college.model.ExamResult" %>
<%@ page import="com.college.model.Exam" %>
<%@ page import="com.college.model.Student" %>
<%@ page import="com.college.model.User" %>

<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;");
    }
%>

<%
    User user = (User) session.getAttribute("user");

    if (user == null || !"ADMIN".equals(user.getRole())) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<ExamResult> results =
        (List<ExamResult>) request.getAttribute("results");

    List<Exam> exams =
        (List<Exam>) request.getAttribute("exams");

    List<Student> students =
        (List<Student>) request.getAttribute("students");

    String status = request.getParameter("status");

    int totalResults = results == null ? 0 : results.size();
    int totalExams = exams == null ? 0 : exams.size();
    int totalStudents = students == null ? 0 : students.size();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Student Results | Campus+</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Arial, sans-serif;
    background: #f5f6fc;
    color: #25243a;
}

.layout {
    display: flex;
    min-height: 100vh;
}

.sidebar {
    width: 245px;
    background: #211b45;
    color: white;
    padding: 28px 18px;
    position: fixed;
    height: 100vh;
    top: 0;
    left: 0;
}

.brand {
    font-size: 25px;
    font-weight: 800;
    margin: 0 0 8px 10px;
}

.brand span {
    color: #a99aff;
}

.sidebar-subtitle {
    color: #aaa4ca;
    font-size: 12px;
    margin: 0 0 35px 10px;
}

.nav-label {
    color: #9189b6;
    font-size: 11px;
    font-weight: 700;
    letter-spacing: 1.5px;
    margin: 25px 10px 12px;
}

.nav-link {
    display: block;
    text-decoration: none;
    color: #d5d1e8;
    padding: 13px 14px;
    border-radius: 9px;
    margin-bottom: 6px;
    font-size: 14px;
    transition: .2s;
}

.nav-link:hover,
.nav-link.active {
    background: #51458d;
    color: white;
}

.main {
    margin-left: 245px;
    width: calc(100% - 245px);
    padding: 32px 38px;
}

.topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 30px;
}

.heading h1 {
    font-size: 28px;
    color: #272348;
    margin-bottom: 6px;
}

.heading p {
    color: #85839b;
    font-size: 14px;
}

.admin-chip {
    background: white;
    padding: 10px 17px;
    border-radius: 30px;
    color: #51458d;
    font-size: 13px;
    font-weight: 700;
    box-shadow: 0 3px 12px rgba(35, 25, 80, .06);
}

.stats {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 20px;
    margin-bottom: 25px;
}

.stat-card {
    background: white;
    padding: 23px;
    border-radius: 15px;
    box-shadow: 0 4px 18px rgba(35, 25, 80, .05);
    border: 1px solid #eeedf6;
}

.stat-card p {
    color: #85839b;
    font-size: 13px;
    margin-bottom: 12px;
}

.stat-card h2 {
    font-size: 29px;
    color: #29234f;
}

.stat-icon {
    float: right;
    width: 45px;
    height: 45px;
    display: grid;
    place-items: center;
    border-radius: 12px;
    background: #eeeaff;
    color: #5c4bb2;
    font-size: 10px;
    font-weight: 800;
}

.panel {
    background: white;
    border-radius: 15px;
    padding: 25px;
    margin-bottom: 25px;
    box-shadow: 0 4px 18px rgba(35, 25, 80, .05);
    border: 1px solid #eeedf6;
}

.panel-header {
    margin-bottom: 22px;
}

.panel-header h2 {
    color: #29234f;
    font-size: 19px;
}

.panel-header p {
    color: #9996aa;
    font-size: 12px;
    margin-top: 5px;
}

.form-grid {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 18px;
}

.field label {
    display: block;
    color: #55516f;
    font-size: 13px;
    font-weight: 650;
    margin-bottom: 8px;
}

.field input,
.field select {
    width: 100%;
    padding: 12px 13px;
    border: 1px solid #e2e0ec;
    border-radius: 9px;
    background: #fbfbfe;
    color: #302d48;
    font-family: inherit;
    font-size: 14px;
    outline: none;
    transition: .2s;
}

.field input:focus,
.field select:focus {
    border-color: #7865d8;
    box-shadow: 0 0 0 3px rgba(120, 101, 216, .12);
    background: white;
}

.form-actions {
    display: flex;
    gap: 10px;
    margin-top: 22px;
}

.btn {
    border: none;
    border-radius: 8px;
    padding: 11px 18px;
    font-weight: 650;
    font-size: 13px;
    cursor: pointer;
    transition: .2s;
    font-family: inherit;
}

.btn-primary {
    background: #5c4bb2;
    color: white;
}

.btn-primary:hover {
    background: #45358f;
}

.btn-light {
    background: #efedf8;
    color: #51458d;
}

.btn-edit {
    background: #fff3d9;
    color: #a66a00;
    padding: 8px 12px;
}

.btn-delete {
    background: #ffe8eb;
    color: #c13d50;
    padding: 8px 12px;
}

.message {
    padding: 13px 16px;
    border-radius: 9px;
    margin-bottom: 20px;
    font-size: 14px;
}

.success {
    background: #e6f7ed;
    color: #187342;
}

.error {
    background: #ffebed;
    color: #b42f42;
}

.table-tools {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 18px;
}

.search-box {
    width: 280px;
    max-width: 100%;
    padding: 11px 13px;
    border: 1px solid #e3e1ed;
    border-radius: 9px;
    outline: none;
    font-family: inherit;
    font-size: 13px;
}

.search-box:focus {
    border-color: #7865d8;
}

.table-wrap {
    overflow-x: auto;
}

table {
    width: 100%;
    border-collapse: collapse;
    min-width: 950px;
}

th {
    background: #f6f4fc;
    color: #615b82;
    text-align: left;
    padding: 14px 13px;
    font-size: 12px;
    font-weight: 700;
    white-space: nowrap;
}

td {
    padding: 14px 13px;
    border-bottom: 1px solid #f0eff5;
    color: #55516a;
    font-size: 13px;
    vertical-align: middle;
}

tbody tr:hover {
    background: #fbfaff;
}

.student-name {
    color: #30294f;
    font-weight: 700;
}

.marks-tag {
    display: inline-block;
    background: #e9f7ef;
    color: #218653;
    padding: 6px 10px;
    border-radius: 7px;
    font-size: 12px;
    font-weight: 700;
}

.action-cell {
    display: flex;
    align-items: center;
    gap: 7px;
}

.action-form {
    display: inline;
}

.empty {
    text-align: center;
    padding: 35px;
    color: #9996aa;
}

@media(max-width: 900px) {
    .sidebar {
        width: 190px;
    }

    .main {
        margin-left: 190px;
        width: calc(100% - 190px);
        padding: 25px 20px;
    }
}

@media(max-width: 650px) {
    .sidebar {
        display: none;
    }

    .main {
        margin-left: 0;
        width: 100%;
        padding: 20px 14px;
    }

    .stats,
    .form-grid {
        grid-template-columns: 1fr;
    }

    .topbar {
        align-items: flex-start;
    }

    .heading h1 {
        font-size: 23px;
    }

    .panel {
        padding: 18px;
    }

    .table-tools {
        align-items: stretch;
        flex-direction: column;
    }

    .search-box {
        width: 100%;
    }
}
</style>
</head>

<body>

<div class="layout">

    <aside class="sidebar">
        <div class="brand">Campus<span>+</span></div>
        <div class="sidebar-subtitle">College Management System</div>

        <div class="nav-label">MAIN MENU</div>
        <a href="dashboard.jsp" class="nav-link">Dashboard</a>
        <a href="departments" class="nav-link">Departments</a>
        <a href="students" class="nav-link">Students</a>
        <a href="faculty" class="nav-link">Faculty</a>
        <a href="courses" class="nav-link">Courses</a>

        <div class="nav-label">ACADEMICS</div>
        <a href="attendance" class="nav-link">Attendance</a>
        <a href="exams" class="nav-link">Examinations</a>
        <a href="exam-results" class="nav-link active">Results</a>

        <div class="nav-label">ACCOUNT</div>
        <a href="logout" class="nav-link">Logout</a>
    </aside>

    <main class="main">

        <div class="topbar">
            <div class="heading">
                <h1>Examination Results</h1>
                <p>Manage student marks and examination performance.</p>
            </div>
            <div class="admin-chip">Administrator</div>
        </div>

        <% if ("success".equals(status)) { %>
            <div class="message success">
                Result operation completed successfully.
            </div>
        <% } else if ("error".equals(status)) { %>
            <div class="message error">
                Operation failed. Check the entered values and duplicate records.
            </div>
        <% } %>

        <section class="stats">

            <div class="stat-card">
                <div class="stat-icon">RESULTS</div>
                <p>Total Result Records</p>
                <h2><%= totalResults %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon">EXAMS</div>
                <p>Available Examinations</p>
                <h2><%= totalExams %></h2>
            </div>

            <div class="stat-card">
                <div class="stat-icon">STUDENTS</div>
                <p>Registered Students</p>
                <h2><%= totalStudents %></h2>
            </div>

        </section>

        <section class="panel">

            <div class="panel-header">
                <h2 id="formTitle">Add Student Result</h2>
                <p>Enter the student's examination marks and remarks.</p>
            </div>

            <form action="exam-results" method="post" id="resultForm">

                <input type="hidden" name="action" id="action" value="add">
                <input type="hidden" name="resultId" id="resultId">

                <div class="form-grid">

                    <div class="field">
                        <label>Select Exam</label>
                        <select name="examId" id="examId" required>
                            <option value="">Select Exam</option>

                            <% if (exams != null) {
                                for (Exam exam : exams) { %>

                                <option value="<%= exam.getExamId() %>"
                                        data-total="<%= exam.getTotalMarks() %>">
                                    <%= esc(exam.getExamName()) %>
                                    - <%= esc(exam.getCourseName()) %>
                                </option>

                            <%  }
                            } %>
                        </select>
                    </div>

                    <div class="field">
                        <label>Select Student</label>
                        <select name="studentId" id="studentId" required>
                            <option value="">Select Student</option>

                            <% if (students != null) {
                                for (Student student : students) { %>

                                <option value="<%= student.getStudentId() %>">
                                    <%= esc(student.getFullName()) %>
                                    - <%= esc(student.getEnrollmentNumber()) %>
                                </option>

                            <%  }
                            } %>
                        </select>
                    </div>

                    <div class="field">
                        <label>Obtained Marks</label>
                        <input type="number" name="obtainedMarks"
                               id="obtainedMarks" min="0" step="0.01"
                               placeholder="Enter obtained marks" required>
                    </div>

                    <div class="field">
                        <label>Remarks</label>
                        <input type="text" name="remarks" id="remarks"
                               placeholder="Enter remarks">
                    </div>

                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary"
                            id="submitButton">
                        Add Result
                    </button>

                    <button type="button" class="btn btn-light"
                            onclick="resetForm()">
                        Clear
                    </button>
                </div>

            </form>

        </section>

        <section class="panel">

            <div class="panel-header">
                <h2>All Student Results</h2>
                <p>View, edit and delete examination result records.</p>
            </div>

            <div class="table-tools">
                <input type="text" id="resultSearch"
                       class="search-box"
                       placeholder="Search student, exam or enrollment..."
                       onkeyup="searchResults()">

                <span style="font-size:12px;color:#9996aa;">
                    Total: <%= totalResults %> results
                </span>
            </div>

            <div class="table-wrap">

                <table id="resultTable">

                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Exam</th>
                            <th>Student</th>
                            <th>Enrollment No.</th>
                            <th>Obtained Marks</th>
                            <th>Total Marks</th>
                            <th>Remarks</th>
                            <th>Actions</th>
                        </tr>
                    </thead>

                    <tbody>

                    <% if (results != null && !results.isEmpty()) {
                        for (ExamResult result : results) { %>

                        <tr>
                            <td><%= result.getResultId() %></td>

                            <td><%= esc(result.getExamName()) %></td>

                            <td class="student-name">
                                <%= esc(result.getStudentName()) %>
                            </td>

                            <td>
                                <%= esc(result.getEnrollmentNumber()) %>
                            </td>

                            <td>
                                <span class="marks-tag">
                                    <%= result.getObtainedMarks() %>
                                </span>
                            </td>

                            <td><%= result.getTotalMarks() %></td>

                            <td><%= esc(result.getRemarks()) %></td>

                            <td>
                                <div class="action-cell">

                                    <button type="button"
                                            class="btn btn-edit edit-result"
                                            data-id="<%= result.getResultId() %>"
                                            data-exam="<%= result.getExamId() %>"
                                            data-student="<%= result.getStudentId() %>"
                                            data-marks="<%= result.getObtainedMarks() %>"
                                            data-remarks="<%= esc(result.getRemarks()) %>">
                                        Edit
                                    </button>

                                    <form action="exam-results" method="post"
                                          class="action-form"
                                          onsubmit="return confirm('Delete this result?');">

                                        <input type="hidden" name="action"
                                               value="delete">

                                        <input type="hidden" name="resultId"
                                               value="<%= result.getResultId() %>">

                                        <button type="submit"
                                                class="btn btn-delete">
                                            Delete
                                        </button>

                                    </form>

                                </div>
                            </td>
                        </tr>

                    <%  }
                    } else { %>

                        <tr>
                            <td colspan="8" class="empty">
                                No results available. Add a student result above.
                            </td>
                        </tr>

                    <% } %>

                    </tbody>
                </table>

            </div>

        </section>

    </main>

</div>

<script>
document.querySelectorAll(".edit-result").forEach(function(button) {

    button.addEventListener("click", function() {

        document.getElementById("resultId").value = this.dataset.id;
        document.getElementById("examId").value = this.dataset.exam;
        document.getElementById("studentId").value = this.dataset.student;
        document.getElementById("obtainedMarks").value = this.dataset.marks;
        document.getElementById("remarks").value = this.dataset.remarks;

        document.getElementById("action").value = "update";

        document.getElementById("formTitle").innerText =
            "Update Student Result";

        document.getElementById("submitButton").innerText =
            "Update Result";

        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });
    });
});

function resetForm() {

    document.getElementById("resultForm").reset();

    document.getElementById("resultId").value = "";
    document.getElementById("action").value = "add";

    document.getElementById("formTitle").innerText =
        "Add Student Result";

    document.getElementById("submitButton").innerText =
        "Add Result";
}

document.getElementById("resultForm").addEventListener("submit", function(e) {

    const exam = document.getElementById("examId");
    const selectedOption = exam.options[exam.selectedIndex];

    if (!selectedOption.value) {
        e.preventDefault();
        alert("Please select an examination.");
        return;
    }

    const total = parseFloat(selectedOption.dataset.total);
    const obtained = parseFloat(
        document.getElementById("obtainedMarks").value
    );

    if (obtained < 0 || obtained > total) {
        e.preventDefault();
        alert("Obtained marks must be between 0 and " + total + ".");
    }
});

function searchResults() {

    var input = document.getElementById("resultSearch")
                     .value.toLowerCase();

    var rows = document.querySelectorAll("#resultTable tbody tr");

    rows.forEach(function(row) {
        row.style.display =
            row.innerText.toLowerCase().includes(input) ? "" : "none";
    });
}
</script>

</body>
</html>
