-- ============================================================
-- CareerCuse: create tables (UP)
-- Run against your own Azure SQL database (connect to it first;
-- Azure SQL does not support switching databases with USE).
-- Schema was rebuilt from what app.py and scripts/generate_data.py expect.
-- ============================================================

CREATE TABLE student (
    student_id        INT IDENTITY(1,1) PRIMARY KEY,
    suid              VARCHAR(20)  NOT NULL UNIQUE,
    first_name        VARCHAR(50)  NOT NULL,
    last_name         VARCHAR(50)  NOT NULL,
    email             VARCHAR(100) NOT NULL UNIQUE,
    phone             VARCHAR(20)  NULL,
    major             VARCHAR(100) NULL,
    minor             VARCHAR(100) NULL,
    school_college    VARCHAR(100) NOT NULL,
    graduation_year   INT          NULL,
    degree_level      VARCHAR(20)  NOT NULL CHECK (degree_level IN ('Bachelors','Masters','PhD')),
    is_international  BIT          NOT NULL DEFAULT 0,
    career_interest   VARCHAR(100) NULL,
    registration_date DATE         NOT NULL DEFAULT CAST(GETDATE() AS DATE)
);
GO

CREATE TABLE employer (
    employer_id         INT IDENTITY(1,1) PRIMARY KEY,
    company_name        VARCHAR(100) NOT NULL UNIQUE,
    industry            VARCHAR(100) NULL,
    city                VARCHAR(100) NULL,
    state               VARCHAR(50)  NULL,
    website             VARCHAR(200) NULL,
    recruiter_name      VARCHAR(100) NULL,
    recruiter_email     VARCHAR(100) NULL,
    visa_sponsorship    BIT NOT NULL DEFAULT 0,
    on_campus_recruiter BIT NOT NULL DEFAULT 0
);
GO

CREATE TABLE job_posting (
    posting_id       INT IDENTITY(1,1) PRIMARY KEY,
    employer_id      INT NOT NULL REFERENCES employer(employer_id),
    title            VARCHAR(100) NOT NULL,
    job_type         VARCHAR(30)  NOT NULL CHECK (job_type IN ('Full-time','Internship','Co-op')),
    location         VARCHAR(100) NULL,
    salary_min       INT NULL,
    salary_max       INT NULL,
    required_skills  VARCHAR(300) NULL,
    visa_sponsorship BIT NOT NULL DEFAULT 0,
    status           VARCHAR(20) NOT NULL DEFAULT 'Open' CHECK (status IN ('Open','Closed','Filled')),
    posted_date      DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    deadline         DATE NULL,
    CONSTRAINT ck_salary CHECK (salary_max IS NULL OR salary_min IS NULL OR salary_max >= salary_min)
);
GO

CREATE TABLE application (
    application_id  INT IDENTITY(1,1) PRIMARY KEY,
    student_id      INT NOT NULL REFERENCES student(student_id),
    posting_id      INT NOT NULL REFERENCES job_posting(posting_id),
    status          VARCHAR(30) NOT NULL DEFAULT 'Submitted'
        CHECK (status IN ('Submitted','Under Review','Interview Scheduled','Offer Extended','Accepted','Rejected','Withdrawn')),
    applied_date    DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    last_updated    DATE NULL,
    referral_source VARCHAR(50) NULL,
    notes           VARCHAR(500) NULL,
    CONSTRAINT uq_application UNIQUE (student_id, posting_id)
);
GO

CREATE TABLE interview (
    interview_id     INT IDENTITY(1,1) PRIMARY KEY,
    application_id   INT NOT NULL REFERENCES application(application_id),
    interview_date   DATE NOT NULL,
    interview_type   VARCHAR(30) NULL,
    location         VARCHAR(50) NULL,
    interviewer_name VARCHAR(100) NULL,
    outcome          VARCHAR(20) NULL CHECK (outcome IN ('Passed','Failed','Pending')),
    feedback         VARCHAR(300) NULL
);
GO

CREATE TABLE career_event (
    event_id           INT IDENTITY(1,1) PRIMARY KEY,
    event_name         VARCHAR(150) NOT NULL,
    event_date         DATE NOT NULL,
    location           VARCHAR(100) NULL,
    event_type         VARCHAR(30) NULL,
    description        VARCHAR(300) NULL,
    expected_attendees INT NULL,
    budget             DECIMAL(10,2) NULL
);
GO

CREATE TABLE event_attendance (
    attendance_id INT IDENTITY(1,1) PRIMARY KEY,
    event_id      INT NOT NULL REFERENCES career_event(event_id),
    student_id    INT NOT NULL REFERENCES student(student_id),
    registered    BIT NOT NULL DEFAULT 1,
    attended      BIT NOT NULL DEFAULT 0,
    notes         VARCHAR(300) NULL,
    CONSTRAINT uq_attendance UNIQUE (event_id, student_id)
);
GO

CREATE TABLE event_employer (
    event_employer_id   INT IDENTITY(1,1) PRIMARY KEY,
    event_id            INT NOT NULL REFERENCES career_event(event_id),
    employer_id         INT NOT NULL REFERENCES employer(employer_id),
    booth_number        VARCHAR(20) NULL,
    positions_available INT NULL,
    CONSTRAINT uq_event_employer UNIQUE (event_id, employer_id)
);
GO

CREATE TABLE placement (
    placement_id   INT IDENTITY(1,1) PRIMARY KEY,
    student_id     INT NOT NULL UNIQUE REFERENCES student(student_id),
    employer_id    INT NOT NULL REFERENCES employer(employer_id),
    posting_id     INT NULL REFERENCES job_posting(posting_id),
    job_title      VARCHAR(100) NULL,
    start_date     DATE NULL,
    salary         INT NULL,
    placement_type VARCHAR(30) NULL,
    notes          VARCHAR(300) NULL
);
GO

CREATE TABLE advisor_note (
    note_id       INT IDENTITY(1,1) PRIMARY KEY,
    student_id    INT NOT NULL REFERENCES student(student_id),
    advisor_name  VARCHAR(100) NOT NULL,
    advisor_email VARCHAR(100) NULL,
    meeting_date  DATE NOT NULL,
    note_type     VARCHAR(30) NULL,
    notes         VARCHAR(500) NULL
);
GO
