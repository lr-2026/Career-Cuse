-- ============================================================
-- CareerCuse: data logic (UP)
-- 2 views, 2 stored procedures, 1 function, 1 trigger
-- Run after 01_create_tables_up.sql and 02_insert_data_up.sql
-- (so the trigger does not change the sample postings while loading).
-- ============================================================

-- ---------- Views ----------
CREATE OR ALTER VIEW v_application_pipeline AS
SELECT a.application_id,
       s.student_id,
       s.first_name + ' ' + s.last_name AS student_name,
       s.school_college,
       s.is_international,
       e.company_name,
       jp.posting_id,
       jp.title AS job_title,
       jp.job_type,
       jp.visa_sponsorship,
       a.status,
       a.applied_date,
       a.last_updated,
       a.referral_source,
       CASE WHEN EXISTS (SELECT 1 FROM interview i WHERE i.application_id = a.application_id)
            THEN 1 ELSE 0 END AS has_interview
FROM application a
JOIN student s      ON a.student_id = s.student_id
JOIN job_posting jp ON a.posting_id = jp.posting_id
JOIN employer e     ON jp.employer_id = e.employer_id;
