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
