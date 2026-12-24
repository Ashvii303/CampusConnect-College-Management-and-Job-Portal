# CampusConnect – Integrated College Management & Job Portal

**An Integrated Platform for Academic Administration and Career Opportunities**

## Overview

CampusConnect is a Java-based web application that integrates College Management System and Job Portal functionalities into a single platform. It is designed to simplify academic administration, manage institutional records, and connect students with employment opportunities.

The system provides centralized management of college activities while enabling companies to publish job opportunities and students to explore and apply for suitable positions.

## Key Features

### 1. College Management System
- Student Management – Manage student records and information.
- Faculty Management – Maintain faculty-related records.
- Department Management – Manage academic departments.
- Course Management – Organize and maintain course information.
- Attendance Management – Maintain student attendance records.
- Fee Management – Manage student fee details and payment status.
- Examination and Results – Manage examination-related information and student results.
- Dashboard – Access important college management information.

### 2. Job Portal
- Company Management – Maintain company information.
- Job Listings – Manage available job opportunities.
- Job Application Management – Manage student job applications.
- Student Career Opportunities – Allow students to explore available jobs.
- Application Tracking – Maintain application-related records.

### 3. Security and Database
- User authentication and login functionality.
- Password hashing using BCrypt.
- MySQL database integration.
- JDBC-based database connectivity.
- Role-based access where implemented.

## Technology Stack

| Component | Technology |
|---|---|
| Programming Language | Java 21 |
| Frontend | HTML, CSS, JavaScript, JSP |
| Backend | Java Servlets |
| Database | MySQL |
| Database Connectivity | JDBC |
| Server | Apache Tomcat 10.1 |
| Build Tool | Apache Maven |
| IDE | Eclipse IDE |
| Security | BCrypt |
| Project Packaging | Maven WAR |

## Project Structure

```text
CampusConnect/
│
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/college/
│   │   │       ├── controller/
│   │   │       ├── dao/
│   │   │       ├── filter/
│   │   │       ├── model/
│   │   │       ├── service/
│   │   │       └── util/
│   │   │
│   │   ├── resources/
│   │   └── webapp/
│   │
│   └── test/
│
├── pom.xml
└── README.md
```

## Installation and Setup

### Prerequisites

Install the following software:

- Java JDK 21
- Eclipse IDE
- Apache Tomcat 10.1
- MySQL Server and MySQL Workbench
- Apache Maven

### Step 1: Clone the Repository

```bash
git clone https://github.com/Ashvii303/CampusConnect-College-Management-and-Job-Portal.git
```

### Step 2: Import into Eclipse

1. Open Eclipse IDE.
2. Select File → Import.
3. Choose Existing Maven Projects.
4. Browse to the cloned project folder.
5. Select the project and click Finish.

### Step 3: Configure MySQL Database

1. Start your MySQL server.
2. Open MySQL Workbench.
3. Create the database required by the project.
4. Configure the database connection details in the project's database connection utility.
5. Ensure the database tables are created according to the application's requirements.

**Note:** Configure your own local database credentials. Do not commit passwords or other secrets to GitHub.

### Step 4: Configure Apache Tomcat

1. Open Eclipse.
2. Navigate to the Servers tab.
3. Add Apache Tomcat 10.1.
4. Configure the project to run on the Tomcat server.

### Step 5: Build and Run

1. Right-click the project.
2. Select Run As → Maven build.
3. Enter `clean package` as the Maven goal.
4. Run the project on Apache Tomcat.
5. Open the application in your browser using the configured local Tomcat context path.

## Project Objectives

- Simplify college administration through digital management.
- Maintain centralized academic records.
- Reduce manual administrative work.
- Integrate career opportunities into the college management platform.
- Improve accessibility to job listings and application information.

## Future Enhancements

- Resume upload and management.
- Email notifications for job applications.
- Advanced placement analytics and reports.
- Online interview scheduling.
- Student performance analytics.
- Cloud deployment and mobile application integration.

## Author

**Ashwini Chandel**

GitHub: [Ashvii303](https://github.com/Ashvii303)

## Repository

[CampusConnect – Integrated College Management & Job Portal](https://github.com/Ashvii303/CampusConnect-College-Management-and-Job-Portal)

---

*Developed as an academic software engineering project to integrate college administration and career management into one platform.*