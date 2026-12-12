-- CareerCuse: drop data logic (DOWN)
DROP TRIGGER   IF EXISTS trg_auto_fill_posting;
DROP PROCEDURE IF EXISTS p_advance_application;
DROP PROCEDURE IF EXISTS p_submit_application;
DROP FUNCTION  IF EXISTS f_student_placement_rate;
DROP VIEW      IF EXISTS v_placement_analytics;
DROP VIEW      IF EXISTS v_application_pipeline;
GO
