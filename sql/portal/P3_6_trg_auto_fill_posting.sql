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
