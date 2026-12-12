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
