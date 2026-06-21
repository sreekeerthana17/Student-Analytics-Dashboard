-- ============================================================
--  STUDENT ACADEMIC PERFORMANCE ANALYTICS
--  Vignan's Institute of Information Technology
--  Database: student_analytics
-- ============================================================

-- STEP 1: CREATE DATABASE
CREATE DATABASE IF NOT EXISTS student_analytics;
USE student_analytics;

-- ============================================================
-- STEP 2: CREATE TABLES
-- ============================================================

CREATE TABLE IF NOT EXISTS Students (
    student_id   INT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    department   VARCHAR(10)  NOT NULL,
    year         INT          NOT NULL,
    section      CHAR(1)      NOT NULL,
    gender       VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS Marks (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    student_id  INT          NOT NULL,
    subject     VARCHAR(60)  NOT NULL,
    internal    INT          NOT NULL,
    external    INT          NOT NULL,
    semester    INT          NOT NULL,
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
);

CREATE TABLE IF NOT EXISTS Attendance (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    student_id     INT         NOT NULL,
    subject        VARCHAR(60) NOT NULL,
    attended       INT         NOT NULL,
    total_classes  INT         NOT NULL,
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
);

-- ============================================================
-- STEP 3: LOAD DATA (import CSVs via MySQL Workbench Table Import
--          or use LOAD DATA INFILE shown below)
-- ============================================================

-- LOAD DATA INFILE 'students.csv'
-- INTO TABLE Students FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS;

-- LOAD DATA INFILE 'marks.csv'
-- INTO TABLE Marks(student_id,subject,internal,external,semester)
-- FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- LOAD DATA INFILE 'attendance.csv'
-- INTO TABLE Attendance(student_id,subject,attended,total_classes)
-- FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n' IGNORE 1 ROWS;


-- ============================================================
-- STEP 4: ANALYTICAL QUERIES (use these for Power BI too)
-- ============================================================

-- Q1: Total marks per student (internal + external)
SELECT
    s.student_id,
    s.name,
    s.department,
    s.year,
    m.subject,
    m.semester,
    m.internal,
    m.external,
    (m.internal + m.external) AS total_marks,
    CASE
        WHEN (m.internal + m.external) >= 50 THEN 'PASS'
        ELSE 'FAIL'
    END AS result
FROM Students s
JOIN Marks m ON s.student_id = m.student_id;


-- Q2: Average marks by department
SELECT
    s.department,
    ROUND(AVG(m.internal + m.external), 2) AS avg_total,
    ROUND(AVG(m.internal), 2)              AS avg_internal,
    ROUND(AVG(m.external), 2)              AS avg_external
FROM Students s
JOIN Marks m ON s.student_id = m.student_id
GROUP BY s.department
ORDER BY avg_total DESC;


-- Q3: Students with attendance below 75%
SELECT
    s.student_id,
    s.name,
    s.department,
    a.subject,
    a.attended,
    a.total_classes,
    ROUND((a.attended / a.total_classes) * 100, 1) AS attendance_pct
FROM Students s
JOIN Attendance a ON s.student_id = a.student_id
WHERE (a.attended / a.total_classes) * 100 < 75
ORDER BY attendance_pct ASC;


-- Q4: Top 5 students by average total marks
SELECT
    s.student_id,
    s.name,
    s.department,
    ROUND(AVG(m.internal + m.external), 2) AS avg_marks
FROM Students s
JOIN Marks m ON s.student_id = m.student_id
GROUP BY s.student_id, s.name, s.department
ORDER BY avg_marks DESC
LIMIT 5;


-- Q5: Pass / Fail count per department
SELECT
    s.department,
    COUNT(CASE WHEN (m.internal + m.external) >= 50 THEN 1 END) AS pass_count,
    COUNT(CASE WHEN (m.internal + m.external) < 50  THEN 1 END) AS fail_count,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(CASE WHEN (m.internal + m.external) >= 50 THEN 1 END) * 100.0 / COUNT(*), 1
    ) AS pass_pct
FROM Students s
JOIN Marks m ON s.student_id = m.student_id
GROUP BY s.department;


-- Q6: Subject-wise average marks (for all departments)
SELECT
    m.subject,
    s.department,
    ROUND(AVG(m.internal + m.external), 2) AS avg_total
FROM Marks m
JOIN Students s ON m.student_id = s.student_id
GROUP BY m.subject, s.department
ORDER BY s.department, avg_total DESC;


-- Q7: Semester-wise performance trend
SELECT
    m.semester,
    s.department,
    ROUND(AVG(m.internal + m.external), 2) AS avg_marks
FROM Marks m
JOIN Students s ON m.student_id = s.student_id
GROUP BY m.semester, s.department
ORDER BY s.department, m.semester;


-- Q8: Full dashboard view (used directly in Power BI)
SELECT
    s.student_id,
    s.name,
    s.department,
    s.year,
    s.section,
    s.gender,
    m.subject,
    m.semester,
    m.internal,
    m.external,
    (m.internal + m.external)                          AS total_marks,
    CASE WHEN (m.internal + m.external) >= 50
         THEN 'Pass' ELSE 'Fail' END                   AS result,
    a.attended,
    a.total_classes,
    ROUND((a.attended / a.total_classes) * 100, 1)     AS attendance_pct,
    CASE WHEN (a.attended / a.total_classes) * 100 >= 75
         THEN 'Eligible' ELSE 'Shortage' END           AS attendance_status
FROM Students s
JOIN Marks      m ON s.student_id = m.student_id
JOIN Attendance a ON s.student_id = a.student_id
               AND m.subject      = a.subject;

-- ============================================================
-- END OF FILE
-- ============================================================
