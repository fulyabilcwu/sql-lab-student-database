
--  Student Information Database

DROP TABLE IF EXISTS ENROLLMENT;
DROP TABLE IF EXISTS COURSE;
DROP TABLE IF EXISTS INSTRUCTOR;
DROP TABLE IF EXISTS STUDENT;

--  STUDENT table

CREATE TABLE STUDENT (
    StudentID   INT          NOT NULL,
    FirstName   VARCHAR(50)  NOT NULL,
    LastName    VARCHAR(50)  NOT NULL,
    Major       VARCHAR(100) NOT NULL,
    AcademicYear VARCHAR(20) NOT NULL,
    CONSTRAINT PK_Student PRIMARY KEY (StudentID)
);


--  INSTRUCTOR table

CREATE TABLE INSTRUCTOR (
    InstructorID   INT          NOT NULL,
    InstructorName VARCHAR(100) NOT NULL,
    Department     VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Instructor PRIMARY KEY (InstructorID)
);

--  COURSE table
--  FK → INSTRUCTOR(InstructorID)

CREATE TABLE COURSE (
    CourseID     INT          NOT NULL,
    CourseTitle  VARCHAR(150) NOT NULL,
    InstructorID INT          NOT NULL,
    CONSTRAINT PK_Course      PRIMARY KEY (CourseID),
    CONSTRAINT FK_Course_Inst FOREIGN KEY (InstructorID)
        REFERENCES INSTRUCTOR(InstructorID)
);


--  ENROLLMENT table
--  FK → STUDENT(StudentID)
--  FK → COURSE(CourseID)

CREATE TABLE ENROLLMENT (
    EnrollmentID INT         NOT NULL,
    StudentID    INT         NOT NULL,
    CourseID     INT         NOT NULL,
    Grade        VARCHAR(2)  DEFAULT NULL,
    CONSTRAINT PK_Enrollment      PRIMARY KEY (EnrollmentID),
    CONSTRAINT FK_Enroll_Student  FOREIGN KEY (StudentID)
        REFERENCES STUDENT(StudentID),
    CONSTRAINT FK_Enroll_Course   FOREIGN KEY (CourseID)
        REFERENCES COURSE(CourseID)
);

-- Verify table creation
SHOW TABLES;

-- Inspect structure of each table
DESCRIBE STUDENT;
DESCRIBE INSTRUCTOR;
DESCRIBE COURSE;
DESCRIBE ENROLLMENT;



--  PART 2: DATA INSERTION


-- Insert INSTRUCTOR first (parent of COURSE)
INSERT INTO INSTRUCTOR (InstructorID, InstructorName, Department) VALUES
    (1, 'Dr. Alice Nguyen',   'Computer Science'),
    (2, 'Prof. Brian Carter', 'Mathematics'),
    (3, 'Dr. Carol Simmons',  'Data Science');

-- Insert STUDENT (parent of ENROLLMENT)
INSERT INTO STUDENT (StudentID, FirstName, LastName, Major, AcademicYear) VALUES
    (101, 'James',   'Anderson', 'Computer Science', 'Sophomore'),
    (102, 'Maria',   'Lopez',    'Data Science',     'Junior'),
    (103, 'Tyler',   'Brooks',   'Mathematics',      'Freshman'),
    (104, 'Priya',   'Patel',    'Computer Science', 'Senior'),
    (105, 'Kevin',   'Zhang',    'Data Science',     'Sophomore');

-- Insert COURSE (references INSTRUCTOR)
INSERT INTO COURSE (CourseID, CourseTitle, InstructorID) VALUES
    (201, 'Introduction to Databases',     1),
    (202, 'Calculus II',                   2),
    (203, 'Machine Learning Fundamentals', 3),
    (204, 'Data Structures & Algorithms',  1);

-- Insert ENROLLMENT (references STUDENT and COURSE)
INSERT INTO ENROLLMENT (EnrollmentID, StudentID, CourseID, Grade) VALUES
    (301, 101, 201, 'A'),
    (302, 101, 204, 'B+'),
    (303, 102, 201, 'A-'),
    (304, 102, 203, 'B'),
    (305, 103, 202, 'C+'),
    (306, 104, 201, 'A'),
    (307, 104, 203, 'A-'),
    (308, 105, 203, 'B+');

-- Verify all inserted data
SELECT * FROM STUDENT;
SELECT * FROM INSTRUCTOR;
SELECT * FROM COURSE;
SELECT * FROM ENROLLMENT;



-- UPDATE AND DELETE OPERATIONS


-- Update the major of one student
UPDATE STUDENT
SET    Major = 'Cybersecurity'
WHERE  StudentID = 103;

SELECT * FROM STUDENT WHERE StudentID = 103;   -- verify

-- 3b. Change the instructor assigned to one course
UPDATE COURSE
SET    InstructorID = 2
WHERE  CourseID = 204;

SELECT * FROM COURSE WHERE CourseID = 204;     -- verify

-- 3c. Update the grade of a student in a course
UPDATE ENROLLMENT
SET    Grade = 'A+'
WHERE  StudentID = 104 AND CourseID = 201;

SELECT * FROM ENROLLMENT WHERE StudentID = 104;  -- verify

-- 3d. Delete one enrollment record (safe – no dependents)
DELETE FROM ENROLLMENT
WHERE  EnrollmentID = 308;

SELECT * FROM ENROLLMENT;   -- verify deletion


DELETE FROM STUDENT
WHERE  StudentID = 102;

-- remove dependent enrollment records first, then delete the student
DELETE FROM ENROLLMENT
WHERE  StudentID = 102;

DELETE FROM STUDENT
WHERE  StudentID = 102;

SELECT * FROM STUDENT;      -- verify student 102 is gone
SELECT * FROM ENROLLMENT;   -- verify related enrollments are gone



--  JOIN QUERIES


-- List all students ordered by last name
SELECT   StudentID, FirstName, LastName, Major, AcademicYear
FROM     STUDENT
ORDER BY LastName ASC;

--  Display all courses taught by a specific instructor
SELECT   c.CourseID, c.CourseTitle, i.InstructorName, i.Department
FROM     COURSE c
JOIN     INSTRUCTOR i ON c.InstructorID = i.InstructorID
WHERE    i.InstructorName = 'Dr. Alice Nguyen'
ORDER BY c.CourseTitle;

--  each student along with the courses they are enrolled in  [JOIN]
SELECT   s.StudentID,
         s.FirstName,
         s.LastName,
         c.CourseTitle,
         i.InstructorName
FROM     ENROLLMENT e
JOIN     STUDENT    s ON e.StudentID   = s.StudentID
JOIN     COURSE     c ON e.CourseID    = c.CourseID
JOIN     INSTRUCTOR i ON c.InstructorID = i.InstructorID
ORDER BY s.LastName, c.CourseTitle;

-- tudent names and their grades for a selected course
--     (Introduction to Databases, CourseID = 201)  [JOIN]
SELECT   s.FirstName,
         s.LastName,
         c.CourseTitle,
         e.Grade
FROM     ENROLLMENT e
JOIN     STUDENT s ON e.StudentID = s.StudentID
JOIN     COURSE  c ON e.CourseID  = c.CourseID
WHERE    c.CourseID = 201
ORDER BY s.LastName;

-- each course along with the number of students enrolled in it
SELECT   c.CourseID,
         c.CourseTitle,
         COUNT(e.StudentID) AS EnrolledStudents
FROM     COURSE c
LEFT JOIN ENROLLMENT e ON c.CourseID = e.CourseID
GROUP BY c.CourseID, c.CourseTitle
ORDER BY EnrolledStudents DESC;

=
