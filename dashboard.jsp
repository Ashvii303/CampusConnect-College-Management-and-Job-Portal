
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.college.model.User" %>

<%!
    public String safe(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    User user = (User) session.getAttribute("user");

    if (user == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    String role = user.getRole();
    String fullName = user.getFullName();
    String email = user.getEmail();

    String firstName = (fullName != null && !fullName.trim().isEmpty())
            ? fullName.trim().split("\\s+")[0] : "User";

    String initial = firstName.substring(0, 1).toUpperCase();

    String roleName = "USER";
    String workspace = "College";

    if ("ADMIN".equals(role)) {
        roleName = "ADMIN";
        workspace = "Admin";
    } else if ("STUDENT".equals(role)) {
        roleName = "STUDENT";
        workspace = "Student";
    } else if ("FACULTY".equals(role)) {
        roleName = "FACULTY";
        workspace = "Faculty";
    } else if ("PLACEMENT_OFFICER".equals(role)) {
        roleName = "PLACEMENT OFFICER";
        workspace = "Placement";
    } else if ("RECRUITER".equals(role)) {
        roleName = "RECRUITER";
        workspace = "Recruiter";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Campus+ | Dashboard</title>

<style>
@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700;800&family=Outfit:wght@400;500;600;700;800&display=swap');

:root {
    --sidebar: #17152f;
    --sidebar-hover: #292447;
    --primary: #7955f6;
    --primary2: #a45af2;
    --pink: #ed70bc;
    --background: #f6f5fb;
    --surface: #ffffff;
    --text: #24213d;
    --muted: #9692aa;
    --border: #ebe9f3;
    --shadow: 0 10px 30px rgba(38, 29, 83, .07);
}

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

html {
    overflow-x: hidden;
}

body {
    font-family: 'DM Sans', sans-serif;
    background: var(--background);
    color: var(--text);
    min-height: 100vh;
    overflow-x: hidden;
}

button, input {
    font: inherit;
}

button {
    cursor: pointer;
}

/* SIDEBAR */

.sidebar {
    position: fixed;
    left: 0;
    top: 0;
    bottom: 0;
    width: 258px;
    padding: 25px 15px;
    background: var(--sidebar);
    color: white;
    z-index: 1000;
    display: flex;
    flex-direction: column;
    overflow-y: auto;
    overflow-x: hidden;
    transition: width .3s ease, transform .3s ease;
}

.brand {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 3px 8px 35px;
    white-space: nowrap;
}

.brand-logo {
    width: 47px;
    height: 47px;
    min-width: 47px;
    border-radius: 15px;
    display: grid;
    place-items: center;
    font-size: 25px;
    background: linear-gradient(135deg, #9870ff, #e66bc2);
    box-shadow: 0 7px 22px rgba(151, 105, 255, .3);
}

.brand-name {
    font-family: 'Outfit', sans-serif;
    font-size: 20px;
    font-weight: 800;
}

.brand-name span {
    color: #c2a9ff;
}

.brand-subtitle {
    color: #aaa5c7;
    font-size: 10px;
    letter-spacing: 1.2px;
    margin-top: 3px;
}

.nav-heading {
    color: #777391;
    font-size: 10px;
    font-weight: 700;
    letter-spacing: 1.6px;
    padding: 15px 12px 9px;
    white-space: nowrap;
}

.nav-link {
    display: flex;
    align-items: center;
    gap: 13px;
    padding: 13px 12px;
    margin: 3px 0;
    border-radius: 11px;
    color: #c5c1d9;
    text-decoration: none;
    font-size: 13px;
    font-weight: 500;
    white-space: nowrap;
    transition: .2s ease;
}

.nav-link:hover {
    background: var(--sidebar-hover);
    color: white;
    transform: translateX(3px);
}

.nav-link.active {
    color: white;
    background: linear-gradient(110deg, #7955f6, #a06af6);
    box-shadow: 0 7px 20px rgba(118, 87, 246, .27);
}

.nav-icon {
    width: 24px;
    min-width: 24px;
    text-align: center;
    font-size: 17px;
}

.sidebar-bottom {
    margin-top: auto;
    padding-top: 20px;
    border-top: 1px solid #302d4c;
}

.logout-link {
    color: #ff9eaf;
}

/* MAIN LAYOUT - WIDTH FIX */

.main {
    margin-left: 258px;
    width: calc(100% - 258px);
    min-width: 0;
    min-height: 100vh;
    overflow-x: hidden;
    transition: margin-left .3s ease, width .3s ease;
}

body.sidebar-collapsed .sidebar {
    width: 82px;
}

body.sidebar-collapsed .main {
    margin-left: 82px;
    width: calc(100% - 82px);
}

body.sidebar-collapsed .brand-text,
body.sidebar-collapsed .nav-heading,
body.sidebar-collapsed .nav-text {
    display: none;
}

body.sidebar-collapsed .brand {
    justify-content: center;
    padding-left: 0;
    padding-right: 0;
}

body.sidebar-collapsed .nav-link {
    justify-content: center;
    padding: 13px 5px;
}

body.sidebar-collapsed .nav-icon {
    font-size: 19px;
}

/* TOP HEADER */

.topbar {
    height: 78px;
    width: 100%;
    padding: 0 30px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 15px;
    background: var(--surface);
    border-bottom: 1px solid var(--border);
    position: sticky;
    top: 0;
    z-index: 500;
}

.top-left {
    display: flex;
    align-items: center;
    gap: 16px;
    min-width: 0;
}

.toggle-btn {
    width: 42px;
    height: 42px;
    flex-shrink: 0;
    border: 1px solid var(--border);
    background: var(--surface);
    color: var(--text);
    border-radius: 12px;
    font-size: 20px;
}

.toggle-btn:hover,
.icon-btn:hover {
    background: #eeeaff;
    color: var(--primary);
}

.page-title {
    font-family: 'Outfit', sans-serif;
    font-size: 20px;
    font-weight: 700;
    white-space: nowrap;
}

.top-right {
    display: flex;
    align-items: center;
    gap: 12px;
}

.search-wrap {
    position: relative;
}

.search-wrap span {
    position: absolute;
    left: 13px;
    top: 10px;
    color: var(--muted);
}

.search-input {
    width: 225px;
    padding: 11px 13px 11px 37px;
    border: 1px solid var(--border);
    background: var(--background);
    color: var(--text);
    border-radius: 11px;
    outline: none;
    font-size: 12px;
}

.search-input:focus {
    border-color: var(--primary);
    box-shadow: 0 0 0 3px rgba(118,87,246,.1);
}

.icon-btn {
    width: 41px;
    height: 41px;
    border: 1px solid var(--border);
    background: var(--surface);
    color: var(--text);
    border-radius: 12px;
    font-size: 18px;
}

.profile-wrap {
    position: relative;
}

.profile-button {
    display: flex;
    align-items: center;
    gap: 10px;
    border: 0;
    background: transparent;
    color: var(--text);
    text-align: left;
}

.avatar {
    width: 42px;
    height: 42px;
    border-radius: 14px;
    display: grid;
    place-items: center;
    background: linear-gradient(135deg, #8b6aff, #ed77bd);
    color: white;
    font-weight: 800;
}

.profile-name {
    font-size: 12px;
    font-weight: 700;
}

.profile-role {
    color: var(--muted);
    font-size: 10px;
    margin-top: 3px;
}

.profile-menu {
    display: none;
    position: absolute;
    top: 53px;
    right: 0;
    width: 190px;
    padding: 10px;
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 13px;
    box-shadow: var(--shadow);
    z-index: 1200;
}

.profile-menu.show {
    display: block;
}

.profile-menu a {
    display: block;
    padding: 11px;
    color: var(--text);
    font-size: 12px;
    text-decoration: none;
    border-radius: 8px;
}

.profile-menu a:hover {
    background: #eeeaff;
    color: var(--primary);
}

/* CONTENT AREA */

.content {
    width: 100%;
    max-width: 1600px;
    min-width: 0;
    margin: 0 auto;
    padding: 30px 35px;
}

/* HERO BANNER */

.hero {
    width: 100%;
    min-height: 245px;
    padding: 38px 43px;
    border-radius: 25px;
    overflow: hidden;
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    color: white;
    background:
        radial-gradient(circle at 85% 5%, rgba(255,255,255,.20), transparent 23%),
        linear-gradient(115deg, #5036c8, #8950ed 57%, #dc70ca);
    box-shadow: 0 17px 40px rgba(112,75,212,.19);
}

.hero::before {
    content: "";
    position: absolute;
    width: 280px;
    height: 280px;
    right: 70px;
    top: -160px;
    border-radius: 50%;
    background: rgba(255,255,255,.13);
}

.hero::after {
    content: "";
    position: absolute;
    width: 210px;
    height: 210px;
    right: -35px;
    bottom: -125px;
    border-radius: 50%;
    background: rgba(255,255,255,.12);
}

.hero-content {
    position: relative;
    z-index: 2;
    max-width: 650px;
}

.hero-tag {
    display: inline-block;
    background: rgba(255,255,255,.18);
    padding: 8px 13px;
    border-radius: 30px;
    font-size: 10px;
    letter-spacing: 1px;
    font-weight: 700;
    margin-bottom: 17px;
}

.hero h1 {
    font-family: 'Outfit', sans-serif;
    font-size: clamp(25px, 3vw, 35px);
    line-height: 1.25;
    margin-bottom: 12px;
}

.hero p {
    color: #f0eaff;
    font-size: 13px;
    line-height: 1.8;
    max-width: 600px;
}

.hero-art {
    position: relative;
    z-index: 2;
    font-size: 85px;
    margin: 0 35px 0 15px;
    filter: drop-shadow(0 12px 12px rgba(0,0,0,.17));
}

/* SECTION HEADING */

.section-header {
    display: flex;
    align-items: end;
    justify-content: space-between;
    margin: 36px 0 19px;
}

.section-header h2 {
    font-family: 'Outfit', sans-serif;
    font-size: 22px;
    font-weight: 700;
}

.section-header p {
    color: var(--muted);
    font-size: 12px;
    margin-top: 6px;
}

/* MODULE GRID */

.card-grid {
    width: 100%;
    min-width: 0;
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 23px;
}

.module-card {
    position: relative;
    width: 100%;
    min-width: 0;
    min-height: 215px;
    padding: 27px;
    border-radius: 20px;
    background: var(--surface);
    border: 1px solid var(--border);
    text-decoration: none;
    color: var(--text);
    overflow: hidden;
    display: flex;
    flex-direction: column;
    box-shadow: 0 5px 18px rgba(48,36,100,.035);
    transition: transform .25s ease, box-shadow .25s ease, border-color .25s ease;
}

.module-card::after {
    content: "";
    position: absolute;
    width: 115px;
    height: 115px;
    right: -38px;
    top: -48px;
    border-radius: 50%;
    background: var(--soft);
    opacity: .85;
    transition: transform .3s ease;
}

.module-card:hover {
    transform: translateY(-7px);
    box-shadow: 0 18px 38px rgba(48,36,100,.12);
    border-color: #d1c4ff;
}

.module-card:hover::after {
    transform: scale(1.35);
}

.card-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    position: relative;
    z-index: 1;
}

.card-icon {
    width: 57px;
    height: 57px;
    display: grid;
    place-items: center;
    border-radius: 17px;
    font-size: 26px;
    background: var(--soft);
    transition: transform .3s ease;
}

.module-card:hover .card-icon {
    transform: scale(1.12) rotate(-5deg);
}

.card-arrow {
    color: #9189b1;
    font-size: 23px;
    transition: .2s;
}

.module-card:hover .card-arrow {
    color: var(--primary);
    transform: translate(4px,-3px);
}

.module-card h3 {
    font-family: 'Outfit', sans-serif;
    font-size: 17px;
    font-weight: 700;
    margin: 22px 0 9px;
    position: relative;
    z-index: 1;
}

.module-card p {
    color: var(--muted);
    font-size: 12px;
    line-height: 1.7;
    position: relative;
    z-index: 1;
}

.purple { --soft: #eeeaff; }
.pink { --soft: #ffedf5; }
.orange { --soft: #fff0e7; }
.blue { --soft: #e9f3ff; }
.green { --soft: #e6f8f2; }
.cyan { --soft: #e4f8fa; }

/* RECRUITER PLACEHOLDERS */

.coming-card {
    cursor: default;
    opacity: .8;
}

.coming-label {
    display: inline-block;
    width: fit-content;
    margin-top: 10px;
    padding: 5px 9px;
    border-radius: 20px;
    background: #fff3d8;
    color: #8c6a31;
    font-size: 10px;
}

/* BOTTOM PANEL */

.bottom-panel {
    margin-top: 27px;
    padding: 22px 25px;
    background: var(--surface);
    border: 1px solid var(--border);
    border-radius: 17px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 15px;
}

.bottom-panel h3 {
    font-family: 'Outfit', sans-serif;
    font-size: 15px;
    margin-bottom: 6px;
}

.bottom-panel p {
    color: var(--muted);
    font-size: 11px;
    line-height: 1.6;
}

.bottom-icon {
    width: 48px;
    height: 48px;
    flex-shrink: 0;
    border-radius: 15px;
    background: #eeeaff;
    color: var(--primary);
    display: grid;
    place-items: center;
    font-size: 23px;
}

.empty-state {
    display: none;
    padding: 35px;
    text-align: center;
    color: var(--muted);
    background: var(--surface);
    border-radius: 15px;
    border: 1px dashed var(--border);
    font-size: 13px;
    margin-top: 15px;
}

.footer {
    padding: 28px 0 8px;
    text-align: center;
    font-size: 10px;
    color: var(--muted);
}

/* DARK MODE */

body.dark {
    --background: #11101f;
    --surface: #1d1b30;
    --text: #f1efff;
    --muted: #aaa6c2;
    --border: #302d49;
}

body.dark .search-input {
    background: #25223c;
    color: white;
}

body.dark .icon-btn:hover,
body.dark .toggle-btn:hover {
    background: #30274e;
}

body.dark .profile-menu a:hover {
    background: #30274e;
}

/* RESPONSIVE */

@media (max-width: 1100px) {
    .card-grid {
        grid-template-columns: repeat(2, minmax(0, 1fr));
    }

    .content {
        padding: 25px;
    }

    .topbar {
        padding: 0 22px;
    }
}

@media (max-width: 760px) {
    .sidebar {
        width: 258px;
        transform: translateX(-100%);
    }

    body.mobile-open .sidebar {
        transform: translateX(0);
    }

    .main,
    body.sidebar-collapsed .main {
        margin-left: 0;
        width: 100%;
    }

    body.sidebar-collapsed .sidebar {
        width: 258px;
    }

    body.sidebar-collapsed .brand-text,
    body.sidebar-collapsed .nav-heading,
    body.sidebar-collapsed .nav-text {
        display: block;
    }

    body.sidebar-collapsed .nav-link {
        justify-content: flex-start;
        padding: 13px 12px;
    }

    .topbar {
        height: 70px;
        padding: 0 15px;
    }

    .content {
        padding: 20px 16px;
    }

    .search-wrap {
        display: none;
    }

    .hero {
        min-height: 205px;
        padding: 28px;
    }

    .hero-art {
        font-size: 60px;
        margin-right: 0;
    }
}

@media (max-width: 520px) {
    .card-grid {
        grid-template-columns: 1fr;
    }

    .hero-art {
        display: none;
    }

    .profile-details {
        display: none;
    }

    .module-card {
        min-height: 185px;
    }

    .section-header h2 {
        font-size: 19px;
    }

    .bottom-panel {
        align-items: flex-start;
    }
}
</style>
</head>

<body>

<!-- SIDEBAR -->

<aside class="sidebar">

    <div class="brand">
        <div class="brand-logo">✦</div>
        <div class="brand-text">
            <div class="brand-name">CAMPUS<span>+</span></div>
            <div class="brand-subtitle">COLLEGE MANAGEMENT</div>
        </div>
    </div>

    <div class="nav-heading">WORKSPACE</div>

    <a href="dashboard.jsp" class="nav-link active">
        <span class="nav-icon">⌂</span>
        <span class="nav-text">Dashboard</span>
    </a>

    <% if ("ADMIN".equals(role)) { %>

        <div class="nav-heading">ACADEMICS</div>
        <a href="departments" class="nav-link"><span class="nav-icon">🏢</span><span class="nav-text">Departments</span></a>
        <a href="students" class="nav-link"><span class="nav-icon">🎓</span><span class="nav-text">Students</span></a>
        <a href="faculty" class="nav-link"><span class="nav-icon">👨‍🏫</span><span class="nav-text">Faculty</span></a>
        <a href="courses" class="nav-link"><span class="nav-icon">📚</span><span class="nav-text">Courses</span></a>
        <a href="attendance" class="nav-link"><span class="nav-icon">📅</span><span class="nav-text">Attendance</span></a>
        <a href="exams" class="nav-link"><span class="nav-icon">📝</span><span class="nav-text">Examinations</span></a>
        <a href="exam-results" class="nav-link"><span class="nav-icon">📊</span><span class="nav-text">Exam Results</span></a>

        <div class="nav-heading">FINANCE</div>
        <a href="fee-structures" class="nav-link"><span class="nav-icon">💳</span><span class="nav-text">Fee Structures</span></a>
        <a href="student-fees" class="nav-link"><span class="nav-icon">💰</span><span class="nav-text">Student Fees</span></a>
        <a href="fee-payments" class="nav-link"><span class="nav-icon">🧾</span><span class="nav-text">Fee Payments</span></a>

        <div class="nav-heading">PLACEMENTS</div>
        <a href="companies" class="nav-link"><span class="nav-icon">🏭</span><span class="nav-text">Companies</span></a>
        <a href="jobs" class="nav-link"><span class="nav-icon">💼</span><span class="nav-text">Jobs</span></a>
        <a href="placement-drives" class="nav-link"><span class="nav-icon">🚀</span><span class="nav-text">Placement Drives</span></a>
        <a href="applications" class="nav-link"><span class="nav-icon">📨</span><span class="nav-text">Applications</span></a>
        <a href="interview-schedules" class="nav-link"><span class="nav-icon">🗓️</span><span class="nav-text">Interviews</span></a>

    <% } else if ("STUDENT".equals(role)) { %>

        <div class="nav-heading">MY ACADEMICS</div>
        <a href="students" class="nav-link"><span class="nav-icon">👤</span><span class="nav-text">My Profile</span></a>
        <a href="attendance" class="nav-link"><span class="nav-icon">📅</span><span class="nav-text">Attendance</span></a>
        <a href="exam-results" class="nav-link"><span class="nav-icon">📊</span><span class="nav-text">Academic Results</span></a>

        <div class="nav-heading">CAREER</div>
        <a href="student-jobs" class="nav-link"><span class="nav-icon">💼</span><span class="nav-text">Available Jobs</span></a>
        <a href="interview-schedules" class="nav-link"><span class="nav-icon">🗓️</span><span class="nav-text">My Interviews</span></a>

    <% } else if ("FACULTY".equals(role)) { %>

        <div class="nav-heading">FACULTY WORKSPACE</div>
        <a href="courses" class="nav-link"><span class="nav-icon">📚</span><span class="nav-text">My Courses</span></a>
        <a href="attendance" class="nav-link"><span class="nav-icon">📅</span><span class="nav-text">Manage Attendance</span></a>
        <a href="exam-results" class="nav-link"><span class="nav-icon">📊</span><span class="nav-text">Academic Results</span></a>
        <a href="faculty-profile" class="nav-link"><span class="nav-icon">👤</span><span class="nav-text">My Profile</span></a>

    <% } else if ("PLACEMENT_OFFICER".equals(role)) { %>

        <div class="nav-heading">PLACEMENT MANAGEMENT</div>
        <a href="companies" class="nav-link"><span class="nav-icon">🏭</span><span class="nav-text">Companies</span></a>
        <a href="placement-drives" class="nav-link"><span class="nav-icon">🚀</span><span class="nav-text">Placement Drives</span></a>
        <a href="applications" class="nav-link"><span class="nav-icon">📨</span><span class="nav-text">Applications</span></a>
        <a href="interview-schedules" class="nav-link"><span class="nav-icon">🗓️</span><span class="nav-text">Interviews</span></a>

    <% } else if ("RECRUITER".equals(role)) { %>

        <div class="nav-heading">RECRUITER</div>
        <div class="nav-link"><span class="nav-icon">🏢</span><span class="nav-text">Company Profile</span></div>
        <div class="nav-link"><span class="nav-icon">💼</span><span class="nav-text">Job Postings</span></div>
        <div class="nav-link"><span class="nav-icon">👥</span><span class="nav-text">Applicants</span></div>

    <% } %>

    <div class="sidebar-bottom">
        <a href="logout" class="nav-link logout-link">
            <span class="nav-icon">↪</span>
            <span class="nav-text">Logout</span>
        </a>
    </div>

</aside>

<!-- MAIN -->

<main class="main">

    <header class="topbar">

        <div class="top-left">
            <button type="button" class="toggle-btn" id="sidebarToggle">☰</button>
            <div class="page-title">Dashboard</div>
        </div>

        <div class="top-right">

            <div class="search-wrap">
                <span>⌕</span>
                <input type="search"
                       id="moduleSearch"
                       class="search-input"
                       placeholder="Search dashboard modules...">
            </div>

            <button type="button" class="icon-btn"
                    id="themeToggle" title="Switch theme">☾</button>

            <div class="profile-wrap">
                <button type="button" class="profile-button" id="profileButton">
                    <div class="avatar"><%= safe(initial) %></div>
                    <div class="profile-details">
                        <div class="profile-name"><%= safe(firstName) %></div>
                        <div class="profile-role"><%= safe(roleName) %></div>
                    </div>
                    <span>⌄</span>
                </button>

                <div class="profile-menu" id="profileMenu">
                    <a href="dashboard.jsp">⌂ &nbsp; Dashboard</a>
                    <a href="logout">↪ &nbsp; Logout</a>
                </div>
            </div>

        </div>
    </header>

    <section class="content">

        <!-- WELCOME BANNER -->

        <section class="hero">
            <div class="hero-content">

                <div class="hero-tag">✦ YOUR CAMPUS WORKSPACE</div>

                <h1>Welcome to Your <%= safe(workspace) %> Workspace!</h1>

                <p>
                    Your complete college management workspace is ready.
                    Explore your modules and manage your activities with ease.
                </p>

            </div>

            <div class="hero-art">🎓</div>
        </section>

        <!-- ADMIN MODULES -->

        <% if ("ADMIN".equals(role)) { %>

            <div class="section-header">
                <div>
                    <h2>Administration Hub</h2>
                    <p>Manage your institution from one workspace.</p>
                </div>
            </div>

            <div class="card-grid">

                <a href="departments" class="module-card purple">
                    <div class="card-top"><div class="card-icon">🏢</div><span class="card-arrow">↗</span></div>
                    <h3>Department Management</h3>
                    <p>Create and manage college departments.</p>
                </a>

                <a href="students" class="module-card pink">
                    <div class="card-top"><div class="card-icon">🎓</div><span class="card-arrow">↗</span></div>
                    <h3>Student Management</h3>
                    <p>Manage student profiles and academic records.</p>
                </a>

                <a href="faculty" class="module-card orange">
                    <div class="card-top"><div class="card-icon">👨‍🏫</div><span class="card-arrow">↗</span></div>
                    <h3>Faculty Management</h3>
                    <p>Manage faculty information and assignments.</p>
                </a>

                <a href="courses" class="module-card blue">
                    <div class="card-top"><div class="card-icon">📚</div><span class="card-arrow">↗</span></div>
                    <h3>Course Management</h3>
                    <p>Organize courses and academic details.</p>
                </a>

                <a href="attendance" class="module-card green">
                    <div class="card-top"><div class="card-icon">📅</div><span class="card-arrow">↗</span></div>
                    <h3>Attendance Management</h3>
                    <p>Manage student attendance records.</p>
                </a>

                <a href="exams" class="module-card cyan">
                    <div class="card-top"><div class="card-icon">📝</div><span class="card-arrow">↗</span></div>
                    <h3>Examination Management</h3>
                    <p>Create and manage examination records.</p>
                </a>

                <a href="exam-results" class="module-card purple">
                    <div class="card-top"><div class="card-icon">📊</div><span class="card-arrow">↗</span></div>
                    <h3>Exam Results</h3>
                    <p>Manage student examination results.</p>
                </a>

                <a href="fee-structures" class="module-card orange">
                    <div class="card-top"><div class="card-icon">💳</div><span class="card-arrow">↗</span></div>
                    <h3>Fee Structures</h3>
                    <p>Manage department-wise semester fees.</p>
                </a>

                <a href="student-fees" class="module-card green">
                    <div class="card-top"><div class="card-icon">💰</div><span class="card-arrow">↗</span></div>
                    <h3>Student Fees</h3>
                    <p>Assign fees and track payment balances.</p>
                </a>

                <a href="fee-payments" class="module-card pink">
                    <div class="card-top"><div class="card-icon">🧾</div><span class="card-arrow">↗</span></div>
                    <h3>Fee Payments</h3>
                    <p>Record payments and view payment history.</p>
                </a>

                <a href="companies" class="module-card blue">
                    <div class="card-top"><div class="card-icon">🏭</div><span class="card-arrow">↗</span></div>
                    <h3>Company Management</h3>
                    <p>Register and manage recruiting companies.</p>
                </a>

                <a href="jobs" class="module-card purple">
                    <div class="card-top"><div class="card-icon">💼</div><span class="card-arrow">↗</span></div>
                    <h3>Job Management</h3>
                    <p>Manage job postings and eligibility.</p>
                </a>

                <a href="placement-drives" class="module-card orange">
                    <div class="card-top"><div class="card-icon">🚀</div><span class="card-arrow">↗</span></div>
                    <h3>Placement Drives</h3>
                    <p>Schedule and manage campus placement drives.</p>
                </a>

                <a href="applications" class="module-card pink">
                    <div class="card-top"><div class="card-icon">📨</div><span class="card-arrow">↗</span></div>
                    <h3>Applications</h3>
                    <p>Review student applications and status.</p>
                </a>

                <a href="interview-schedules" class="module-card cyan">
                    <div class="card-top"><div class="card-icon">🗓️</div><span class="card-arrow">↗</span></div>
                    <h3>Interview Management</h3>
                    <p>Schedule interviews and manage results.</p>
                </a>

            </div>

        <!-- STUDENT MODULES -->

        <% } else if ("STUDENT".equals(role)) { %>

            <div class="section-header">
                <div>
                    <h2>My Student Workspace</h2>
                    <p>Access your academics and career opportunities.</p>
                </div>
            </div>

            <div class="card-grid">

                <a href="students" class="module-card purple">
                    <div class="card-top"><div class="card-icon">👤</div><span class="card-arrow">↗</span></div>
                    <h3>My Profile</h3>
                    <p>View your personal and academic information.</p>
                </a>

                <a href="attendance" class="module-card blue">
                    <div class="card-top"><div class="card-icon">📅</div><span class="card-arrow">↗</span></div>
                    <h3>My Attendance</h3>
                    <p>View attendance records and subject details.</p>
                </a>

                <a href="exam-results" class="module-card pink">
                    <div class="card-top"><div class="card-icon">📊</div><span class="card-arrow">↗</span></div>
                    <h3>Academic Results</h3>
                    <p>View your examination marks and results.</p>
                </a>

                <a href="student-jobs" class="module-card orange">
                    <div class="card-top"><div class="card-icon">💼</div><span class="card-arrow">↗</span></div>
                    <h3>Available Jobs</h3>
                    <p>Explore eligible jobs and placement opportunities.</p>
                </a>

                <a href="interview-schedules" class="module-card green">
                    <div class="card-top"><div class="card-icon">🗓️</div><span class="card-arrow">↗</span></div>
                    <h3>My Interviews</h3>
                    <p>View interview schedules and feedback.</p>
                </a>

            </div>

        <!-- FACULTY MODULES -->

        <% } else if ("FACULTY".equals(role)) { %>

            <div class="section-header">
                <div>
                    <h2>Faculty Workspace</h2>
                    <p>Manage your courses and academic responsibilities.</p>
                </div>
            </div>

            <div class="card-grid">

                <a href="courses" class="module-card purple">
                    <div class="card-top"><div class="card-icon">📚</div><span class="card-arrow">↗</span></div>
                    <h3>My Courses</h3>
                    <p>View your assigned courses.</p>
                </a>

                <a href="attendance" class="module-card blue">
                    <div class="card-top"><div class="card-icon">📅</div><span class="card-arrow">↗</span></div>
                    <h3>Manage Attendance</h3>
                    <p>Mark and manage student attendance.</p>
                </a>

                <a href="exam-results" class="module-card pink">
                    <div class="card-top"><div class="card-icon">📊</div><span class="card-arrow">↗</span></div>
                    <h3>Academic Results</h3>
                    <p>View academic results for your courses.</p>
                </a>

                <a href="faculty-profile" class="module-card orange">
                    <div class="card-top"><div class="card-icon">👤</div><span class="card-arrow">↗</span></div>
                    <h3>My Profile</h3>
                    <p>View your faculty profile and details.</p>
                </a>

            </div>

        <!-- PLACEMENT OFFICER MODULES -->

        <% } else if ("PLACEMENT_OFFICER".equals(role)) { %>

            <div class="section-header">
                <div>
                    <h2>Placement Workspace</h2>
                    <p>Manage recruitment and campus placement activities.</p>
                </div>
            </div>

            <div class="card-grid">

                <a href="companies" class="module-card purple">
                    <div class="card-top"><div class="card-icon">🏭</div><span class="card-arrow">↗</span></div>
                    <h3>Companies</h3>
                    <p>Manage recruiting companies.</p>
                </a>

                <a href="placement-drives" class="module-card orange">
                    <div class="card-top"><div class="card-icon">🚀</div><span class="card-arrow">↗</span></div>
                    <h3>Placement Drives</h3>
                    <p>Manage campus placement drives.</p>
                </a>

                <a href="applications" class="module-card pink">
                    <div class="card-top"><div class="card-icon">📨</div><span class="card-arrow">↗</span></div>
                    <h3>Applications</h3>
                    <p>Monitor student applications.</p>
                </a>

                <a href="interview-schedules" class="module-card blue">
                    <div class="card-top"><div class="card-icon">🗓️</div><span class="card-arrow">↗</span></div>
                    <h3>Interview Management</h3>
                    <p>Schedule interviews and update results.</p>
                </a>

            </div>

        <!-- RECRUITER MODULES -->

        <% } else if ("RECRUITER".equals(role)) { %>

            <div class="section-header">
                <div>
                    <h2>Recruiter Workspace</h2>
                    <p>Recruiter features are not yet connected.</p>
                </div>
            </div>

            <div class="card-grid">

                <div class="module-card coming-card purple">
                    <div class="card-top"><div class="card-icon">🏢</div></div>
                    <h3>Company Profile</h3>
                    <p>Company information management.</p>
                    <span class="coming-label">Coming soon</span>
                </div>

                <div class="module-card coming-card orange">
                    <div class="card-top"><div class="card-icon">💼</div></div>
                    <h3>Post Jobs</h3>
                    <p>Create job and internship postings.</p>
                    <span class="coming-label">Coming soon</span>
                </div>

                <div class="module-card coming-card blue">
                    <div class="card-top"><div class="card-icon">👥</div></div>
                    <h3>Applicants</h3>
                    <p>View and manage applicants.</p>
                    <span class="coming-label">Coming soon</span>
                </div>

            </div>

        <% } else { %>

            <div class="section-header">
                <div>
                    <h2>Workspace unavailable</h2>
                    <p>Your account role does not have a configured dashboard.</p>
                </div>
            </div>

        <% } %>

        <div class="empty-state" id="emptyState">
            No matching modules found. Try another search.
        </div>

        <div class="bottom-panel">
            <div>
                <h3>Everything in one place ✨</h3>
                <p>Use the navigation menu or search to quickly access your workspace modules.</p>
            </div>
            <div class="bottom-icon">✦</div>
        </div>

        <footer class="footer">
            CAMPUS+ &nbsp; | &nbsp; College Management System
        </footer>

    </section>
</main>

<script>

/* SIDEBAR */

const sidebarToggle = document.getElementById("sidebarToggle");

sidebarToggle.addEventListener("click", function() {
    if (window.innerWidth <= 760) {
        document.body.classList.toggle("mobile-open");
    } else {
        document.body.classList.toggle("sidebar-collapsed");
    }
});

/* CLOSE MOBILE SIDEBAR */

document.addEventListener("click", function(event) {
    if (
        window.innerWidth <= 760 &&
        document.body.classList.contains("mobile-open") &&
        !event.target.closest(".sidebar") &&
        !event.target.closest("#sidebarToggle")
    ) {
        document.body.classList.remove("mobile-open");
    }
});

/* PROFILE DROPDOWN */

const profileButton = document.getElementById("profileButton");
const profileMenu = document.getElementById("profileMenu");

profileButton.addEventListener("click", function(event) {
    event.stopPropagation();
    profileMenu.classList.toggle("show");
});

document.addEventListener("click", function(event) {
    if (!event.target.closest(".profile-wrap")) {
        profileMenu.classList.remove("show");
    }
});

/* DARK AND LIGHT MODE */

const themeToggle = document.getElementById("themeToggle");

themeToggle.addEventListener("click", function() {
    document.body.classList.toggle("dark");

    themeToggle.textContent =
        document.body.classList.contains("dark") ? "☀" : "☾";
});

/* LIVE MODULE SEARCH */

const moduleSearch = document.getElementById("moduleSearch");
const moduleCards = document.querySelectorAll(".module-card");
const emptyState = document.getElementById("emptyState");

moduleSearch.addEventListener("input", function() {
    const query = this.value.toLowerCase().trim();
    let visibleCount = 0;

    moduleCards.forEach(function(card) {
        const matches = card.textContent.toLowerCase().includes(query);

        card.style.display = matches ? "flex" : "none";

        if (matches) {
            visibleCount++;
        }
    });

    emptyState.style.display =
        visibleCount === 0 ? "block" : "none";
});

</script>

</body>
</html>
