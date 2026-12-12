-- ============================================================
-- CareerCuse: 16 analytical queries (run one at a time)
-- ============================================================

-- 1. Row counts per table
SELECT 'student' AS tbl, COUNT(*) AS n FROM student UNION ALL
SELECT 'employer', COUNT(*) FROM employer UNION ALL
SELECT 'job_posting', COUNT(*) FROM job_posting UNION ALL
SELECT 'application', COUNT(*) FROM application UNION ALL
SELECT 'interview', COUNT(*) FROM interview UNION ALL
SELECT 'placement', COUNT(*) FROM placement;

-- 2. Overall placement rate
SELECT CAST(COUNT(DISTINCT p.student_id) * 100.0 / COUNT(DISTINCT s.student_id) AS DECIMAL(5,1)) AS placement_rate_pct
FROM student s LEFT JOIN placement p ON s.student_id = p.student_id;

-- 3. Placement rate by school (view)
SELECT school_college, SUM(total_students) AS total, SUM(placed_students) AS placed
FROM v_placement_analytics GROUP BY school_college ORDER BY placed DESC;

-- 4. Placement rate for one school (function)
SELECT dbo.f_student_placement_rate('Whitman School of Management') AS whitman_rate_pct;

-- 5. Application funnel
SELECT status, COUNT(*) AS n FROM application GROUP BY status ORDER BY n DESC;

-- 6. Top 5 employers by placements
SELECT TOP 5 e.company_name, COUNT(*) AS placements
FROM placement p JOIN employer e ON p.employer_id = e.employer_id
GROUP BY e.company_name ORDER BY placements DESC;

-- 7. Average salary by industry
SELECT e.industry, AVG(p.salary) AS avg_salary, COUNT(*) AS placements
FROM placement p JOIN employer e ON p.employer_id = e.employer_id
GROUP BY e.industry ORDER BY avg_salary DESC;

-- 8. International vs domestic placement
SELECT CASE WHEN s.is_international = 1 THEN 'International' ELSE 'Domestic' END AS student_type,
       COUNT(DISTINCT s.student_id) AS total, COUNT(DISTINCT p.student_id) AS placed
FROM student s LEFT JOIN placement p ON s.student_id = p.student_id
GROUP BY s.is_international;

-- 9. Open postings that sponsor visas
SELECT e.company_name, jp.title, jp.job_type, jp.deadline
FROM job_posting jp JOIN employer e ON jp.employer_id = e.employer_id
WHERE jp.status = 'Open' AND jp.visa_sponsorship = 1
ORDER BY jp.deadline;

-- 10. Applications per posting (most popular)
SELECT TOP 10 jp.posting_id, e.company_name, jp.title, COUNT(*) AS applications
FROM application a
JOIN job_posting jp ON a.posting_id = jp.posting_id
JOIN employer e ON jp.employer_id = e.employer_id
GROUP BY jp.posting_id, e.company_name, jp.title ORDER BY applications DESC;

-- 11. Interview outcomes by type
SELECT interview_type, outcome, COUNT(*) AS n
FROM interview GROUP BY interview_type, outcome ORDER BY interview_type, outcome;

-- 12. Applications by referral source
SELECT referral_source, COUNT(*) AS applications
FROM application GROUP BY referral_source ORDER BY applications DESC;

-- 13. Career event attendance rate
SELECT ce.event_name,
       COUNT(*) AS registered,
       SUM(CASE WHEN ea.attended = 1 THEN 1 ELSE 0 END) AS attended
FROM career_event ce JOIN event_attendance ea ON ce.event_id = ea.event_id
GROUP BY ce.event_name ORDER BY attended DESC;

-- 14. Event cost per placement (placements among attendees)
SELECT ce.event_name, ce.budget,
       COUNT(DISTINCT p.placement_id) AS placements,
       CASE WHEN COUNT(DISTINCT p.placement_id) > 0
            THEN CAST(ce.budget / COUNT(DISTINCT p.placement_id) AS DECIMAL(10,2)) END AS cost_per_placement
FROM career_event ce
LEFT JOIN event_attendance ea ON ce.event_id = ea.event_id AND ea.attended = 1
LEFT JOIN placement p ON ea.student_id = p.student_id
GROUP BY ce.event_id, ce.event_name, ce.budget ORDER BY cost_per_placement;

-- 15. Students with no applications
SELECT s.student_id, s.first_name, s.last_name, s.school_college
FROM student s LEFT JOIN application a ON s.student_id = a.student_id
WHERE a.application_id IS NULL ORDER BY s.last_name;

-- 16. Advisor meetings per student (most advised)
SELECT TOP 10 s.first_name + ' ' + s.last_name AS student, COUNT(*) AS meetings
FROM advisor_note n JOIN student s ON n.student_id = s.student_id
GROUP BY s.first_name, s.last_name ORDER BY meetings DESC;
