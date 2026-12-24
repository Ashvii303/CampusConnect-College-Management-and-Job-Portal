
<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.college.model.Job" %>

<%
    if (session.getAttribute("userRole") == null ||
        !"STUDENT".equals(session.getAttribute("userRole"))) {
        response.sendRedirect("index.jsp");
        return;
    }

    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Available Jobs</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f4f6f9;
            margin: 0;
            padding: 30px;
        }

        .container {
            max-width: 1100px;
            margin: auto;
        }

        h2 {
            color: #243b55;
        }

        .back {
            display: inline-block;
            margin-bottom: 20px;
            color: #2563eb;
            text-decoration: none;
        }

        .job-card {
            background: white;
            padding: 22px;
            margin-bottom: 18px;
            border-radius: 10px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.08);
        }

        .job-card h3 {
            color: #243b55;
            margin-top: 0;
        }

        .job-details {
            line-height: 1.8;
            color: #444;
        }

        .apply-btn {
            background: #2563eb;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }

        .apply-btn:hover {
            background: #1d4ed8;
        }

        .empty {
            background: white;
            padding: 25px;
            border-radius: 8px;
            color: #777;
        }
    </style>
</head>

<body>

<div class="container">

    <a href="dashboard.jsp" class="back">
        ← Back to Dashboard
    </a>

    <h2>Available Job Opportunities</h2>

    <%
        if (jobs != null && !jobs.isEmpty()) {

            for (Job job : jobs) {
    %>

    <div class="job-card">

        <h3><%= job.getJobTitle() %></h3>

        <div class="job-details">

            <p>
                <strong>Company:</strong>
                <%= job.getCompanyName() %>
            </p>

            <p>
                <strong>Job Type:</strong>
                <%= job.getJobType() %>
            </p>

            <p>
                <strong>Required Skills:</strong>
                <%= job.getRequiredSkills() == null
                    ? "Not specified" : job.getRequiredSkills() %>
            </p>

            <p>
                <strong>Minimum CGPA:</strong>
                <%= job.getMinimumCgpa() %>
            </p>

            <p>
                <strong>Eligible Branch:</strong>
                <%= job.getEligibleBranch() == null
                    ? "All branches" : job.getEligibleBranch() %>
            </p>

            <p>
                <strong>Package:</strong>
                &#8377;<%= String.format("%,.2f",
                    job.getPackageAmount()) %>
            </p>

            <p>
                <strong>Application Deadline:</strong>
                <%= job.getApplicationDeadline() %>
            </p>

            <p>
                <strong>Description:</strong>
                <%= job.getJobDescription() == null
                    ? "No description available"
                    : job.getJobDescription() %>
            </p>

        </div>

        <form action="applications" method="post"
              onsubmit="return confirm('Are you sure you want to apply for this job?');">

            <input type="hidden" name="action" value="apply">

            <input type="hidden"
                   name="jobId"
                   value="<%= job.getJobId() %>">

            <button type="submit" class="apply-btn">
                Apply Now
            </button>

        </form>

    </div>

    <%
            }

        } else {
    %>

        <div class="empty">
            No job opportunities are currently available.
        </div>

    <% } %>

</div>

</body>
</html>
