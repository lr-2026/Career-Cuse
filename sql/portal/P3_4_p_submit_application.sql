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
