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
GO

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
GO

-- ---------- Function ----------
CREATE OR ALTER FUNCTION f_student_placement_rate (@school VARCHAR(100))
RETURNS DECIMAL(5,1)
AS
BEGIN
    DECLARE @total INT, @placed INT;
    SELECT @total = COUNT(*) FROM student WHERE school_college = @school;
    SELECT @placed = COUNT(DISTINCT p.student_id)
    FROM placement p JOIN student s ON p.student_id = s.student_id
    WHERE s.school_college = @school;
    RETURN CASE WHEN @total = 0 THEN 0
                ELSE CAST(@placed * 100.0 / @total AS DECIMAL(5,1)) END;
END;
GO

-- ---------- Stored procedures ----------
CREATE OR ALTER PROCEDURE p_submit_application
    @student_id      INT,
    @posting_id      INT,
    @referral_source VARCHAR(50),
    @notes           VARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM student WHERE student_id = @student_id)
        THROW 50001, 'Student does not exist.', 1;

    IF NOT EXISTS (SELECT 1 FROM job_posting WHERE posting_id = @posting_id)
        THROW 50002, 'Job posting does not exist.', 1;

    IF NOT EXISTS (SELECT 1 FROM job_posting WHERE posting_id = @posting_id AND status = 'Open')
        THROW 50003, 'This job posting is not open.', 1;

    IF EXISTS (SELECT 1 FROM application WHERE student_id = @student_id AND posting_id = @posting_id)
        THROW 50004, 'This student has already applied to this posting.', 1;

    INSERT INTO application (student_id, posting_id, status, applied_date, last_updated, referral_source, notes)
    VALUES (@student_id, @posting_id, 'Submitted',
            CAST(GETDATE() AS DATE), CAST(GETDATE() AS DATE), @referral_source, @notes);
END;
GO

CREATE OR ALTER PROCEDURE p_advance_application
    @application_id INT,
    @new_status     VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @current VARCHAR(30);

    SELECT @current = status FROM application WHERE application_id = @application_id;

    IF @current IS NULL
        THROW 50010, 'Application does not exist.', 1;

    IF @new_status NOT IN ('Under Review','Interview Scheduled','Offer Extended','Accepted','Rejected','Withdrawn')
        THROW 50011, 'Invalid status.', 1;

    IF @current IN ('Accepted','Rejected','Withdrawn')
        THROW 50012, 'This application is already closed and cannot be changed.', 1;

    UPDATE application
    SET status = @new_status,
        last_updated = CAST(GETDATE() AS DATE)
    WHERE application_id = @application_id;
END;
GO

-- ---------- Trigger ----------
-- When a student is placed through a posting, mark that posting as Filled.
CREATE OR ALTER TRIGGER trg_auto_fill_posting
ON placement
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE jp
    SET jp.status = 'Filled'
    FROM job_posting jp
    JOIN inserted i ON jp.posting_id = i.posting_id
    WHERE jp.status = 'Open';
END;
GO
