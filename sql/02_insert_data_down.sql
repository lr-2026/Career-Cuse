-- CareerCuse: remove sample data (DOWN). Resets identity counters.
DELETE FROM advisor_note;      DBCC CHECKIDENT ('advisor_note', RESEED, 0);
DELETE FROM placement;         DBCC CHECKIDENT ('placement', RESEED, 0);
DELETE FROM event_employer;    DBCC CHECKIDENT ('event_employer', RESEED, 0);
DELETE FROM event_attendance;  DBCC CHECKIDENT ('event_attendance', RESEED, 0);
DELETE FROM career_event;      DBCC CHECKIDENT ('career_event', RESEED, 0);
DELETE FROM interview;         DBCC CHECKIDENT ('interview', RESEED, 0);
DELETE FROM application;       DBCC CHECKIDENT ('application', RESEED, 0);
DELETE FROM job_posting;       DBCC CHECKIDENT ('job_posting', RESEED, 0);
DELETE FROM employer;          DBCC CHECKIDENT ('employer', RESEED, 0);
DELETE FROM student;           DBCC CHECKIDENT ('student', RESEED, 0);
GO
