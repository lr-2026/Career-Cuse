CREATE OR ALTER VIEW v_placement_analytics AS
SELECT s.school_college,
       s.major,
       COUNT(DISTINCT s.student_id) AS total_students,
       COUNT(DISTINCT p.student_id) AS placed_students,
       CAST(COUNT(DISTINCT p.student_id) * 100.0 /
            NULLIF(COUNT(DISTINCT s.student_id), 0) AS DECIMAL(5,1)) AS placement_rate_pct,
       AVG(CAST(p.salary AS DECIMAL(12,2))) AS avg_salary
FROM student s
LEFT JOIN placement p ON s.student_id = p.student_id
GROUP BY s.school_college, s.major;
