--Scenario: UH Course Management Database
--
--Contents
--Overall context		
--Database structure		
--A)	Initial setup		
--1)	Download UH DB		
--2)	RUN UH DB			
--3)	check Tables 		
--4)	Insert Values		
--5)	download working SQL	
--6)	write necessary SQL	
--B)	Views				
--7) Security			
--8) Integrity			
--9) Accessibility		
--C) Triggers			
--10)  Data Integrity		
--11) Constraints		
--D) Sequences			
--12 Generating unique primary key	
--13) Adding DBMS statements	
--E) Functions and Procedures	
--14) Function	
--14) Procedures	
--F) Indexes	
--15) Speeding up email Search	
--16) Speeding up joins	
--17) Enforcing  uniqueness	
--18) composite index	
--G) Exception Handling	

--
--
--Overall context
-- University of Hertfordshire wants to design a database-based web page application for handling course management system 
-- that allow them to store information and process data related 
-- to different courses they offer at different level, student registration, faculty assignments and department.
-- By nature, the system is having complex relationships and hierarchies among various entities. 
--?
--Database structure
--
--Student (StudentID,Name,Email,Dob,Major)
--�	Connected to Enrollment (one to many)
--�	Connected to Faculty (one to many via Advise)
--Faculty (FacultyID,FacultyName,Email,DepartmentID)
--�	Connected to Course (one-to-many).
--�	Connected to Department (many-to-one).
--�	Connected to OfficeHours (one-to-one).
--Course (CourseID,CourseName,Credits,Semester,departmentID,facultyID,skill)
--�	Connected to Enrollment (many-to-many).
--�	Connected to Department (many-to-one).
--�	Connected to Prerequisite (many-to-many).
--Department (DepartmentID,DepartmentName,head )
--�	Connected to Course (one-to-many).
--�	Connected to Faculty (one-to-many).
--Enrollment (EnrollmentID,StudentID,CourseID,Semester,Grade)
--�	Connects Student and Course.
--Prerequisite
--�	Connects Course to other Course entities.
--OfficeHours
--�	Connected to Faculty (one-to-one).
--
--?
--A)	Initial setup
--1)	Download UH_Course_Management_DB.sql
--2)	Run UH_Course_Management_DB.sql in SQL Server
--3)	Make sure all tables are in your UH Oracle Account
--4)	Check data in the tables
--5)	Download CW_AdvanceSQL2024.sql file
--6)	Write necessary SQL syntax in the file as mentioned.




-----------------------------------------------------------------------------------------------------------------------------------------------------------
--B)	Views
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--Views have a few uses such as 
--�	Show selected data
--�	restrict data 
--�	ensure integrity (accuracy) 
--�	simplify complex queries. 

--7) Security
--Views are used to shape the data showing only relevant information or restricting data.
--7.a) Create a view named StudentView that provides basic student information from the student table, 
-- the view should not show the email or birth date as these two attributes are considered sensitive.
-- ###############################
-- WRITE YOUR SQL HERE

CREATE VIEW StudentView AS
SELECT 
STUDENTID, 
NAME, 
MAJOR, 
SKILL 
FROM 
A1_STUDENT



-- ###############################
--7.b) write a sql query to display all records from the view StudentView 1 marks
-- ###############################
-- WRITE YOUR SQL HERE


SELECT * FROM StudentView;








-- ###############################
--8) Integrity
--Database integrity is making sure data is accurate
-- 8.a) Create a view called CourseOfferToStudent that will only show courses within their own department. 
-- The view should show studentid, coursename,, and number of credits for the course
-- ###############################
-- WRITE YOUR SQL HERE

CREATE VIEW CourseOfferToStudent AS
SELECT 
    A1_Student.StudentID,     
    A1_Course.CourseName,      
    A1_Course.Credits          
FROM 
    A1_Student
JOIN 
    A1_Enrollment ON A1_Student.StudentID = A1_Enrollment.StudentID
JOIN 
    A1_Course ON A1_Enrollment.CourseID = A1_Course.CourseID
JOIN 
    A1_Department ON A1_Course.DepartmentID = A1_Department.DepartmentID
WHERE 
    A1_Student.Major = A1_Department.DepartmentName; 




-- ###############################
--9) Accessibility 
--View can simplify complex queries for user.
-- Create a view called FacultyCourseSchedule showing faculty id, faculty name, 
-- course that the faculty member teaches, the day of week of the course  is taught, the start and 
-- end of the office hours for the course.
-- ###############################
-- WRITE YOUR SQL HERE


CREATE OR REPLACE VIEW FacultyCourseSchedule AS
SELECT 
    f.FacultyID, 
    f.Name, 
    c.CourseName, 
    o.DayOfWeek, 
    o.TimeStart, 
    o.TimeEnd
FROM 
    A1_Faculty f
JOIN 
    A1_OfficeHours o ON f.FacultyID = o.FacultyID
JOIN 
    A1_Course c ON f.FacultyID = c.FacultyID;


-- ###############################

-----------------------------------------------------------------------------------------------------------------------------------------------------------
--C) Triggers
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--Triggers can be used to maintain data integrity by checking and forcing constraints before the data is inserted, updated, or deleted.
--10)  Data Integrity
--10.a) Write a trigger called FacultyCourseSchedule   ensuring course credits cannot be negative when a record is inserted or updated for the course entity. 
-- The trigger should prevent any update and should not show any error to the caller
-- ###############################
-- WRITE YOUR SQL HERE


CREATE OR REPLACE TRIGGER FacultyCourseSchedule
BEFORE INSERT OR UPDATE ON A1_Course
FOR EACH ROW
BEGIN
    IF :NEW.Credits < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Course credits cannot be negative.');
    END IF;
END;
/








-- ###############################
--c)	Insert into the database to prove that the logic works
SELECT * FROM A1_Course WHERE CourseID = 4;

--tODO
--?
--
--11) Constraints
--a) Write a trigger called PreventMaxCoursesExceededPerSemester  to  prevent a student from enrolling in more than 2 courses per semester. 
-- If a third course is inserted for that semester then the trigger should raise an application error and give the message , 
-- 'Student cannot enroll in more than 2 courses per semester.
-- ###############################
-- WRITE YOUR SQL HERE


CREATE OR REPLACE TRIGGER PreventMaxCoursesExceededPerSemester
BEFORE INSERT OR UPDATE ON A1_ENROLLMENT
FOR EACH ROW
DECLARE
    Course_Count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO Course_Count
    FROM A1_ENROLLMENT
    WHERE STUDENTID = :NEW.STUDENTID
      AND SEMESTER = :NEW.SEMESTER;

    IF Course_Count >= 2 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Student cannot enroll in more than 2 courses per semester.');
    END IF;
END;
/



-- ###############################
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--D) Sequences
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--Sequences can be used to create unique primary keys, or to create a set of number that are repeated to a set step level.
--12 Generating unique primary key
--When inserting new student records, a  unique StudentID is required for each student. A sequence can be used to achieve this.
--12.a)	Create a sequence called student_id_seq which will start from 100000 and increment by 1. 
-- ###############################
-- WRITE YOUR SQL HERE


CREATE SEQUENCE student_id_seq
START WITH 100000
INCREMENT BY 1
NOCACHE
NOCYCLE;


-- ###############################
--
--12.b)	Write a select statement to get the next value from sequence_id_seg
-- ###############################
-- WRITE YOUR SQL HERE



SELECT student_id_seq.NEXTVAL from dual;


-- ###############################

--12.c)	Insert into student with email sequence@herts.ac.uk and use student_id_seq to insert the next unique value in the sequence
-- ###############################
-- WRITE YOUR SQL HERE


INSERT INTO A1_Student (StudentID, Email, Name)VALUES (student_id_seq.NEXTVAL, 'sequence@herts.ac.uk', 'StudentName Test');








-- ###############################
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--E) Functions and Procedures
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--Functions and Procedures in SQL are useful for encapsulating business login and performing repetitive tasks. 
-- Functions are typically simple and used as part of a SQL statement and procedures are generally more complex
--13) Function
--13.a) Write a simple function called �calculateGPA� that takes StudentID and returns Grade Point Average (GPA) of the student. 
--Note: The GPA of students are calculated from the credit attribute on the enrolment entity.
--Grade to credit conversion formula:
--  Grade = 'A' THEN 4.0 * Credits
--  Grade = 'B' THEN 3.0 * Credits
--  Grade = 'C' THEN 2.0 * Credits
--  Grade = 'D' THEN 1.0 *  Credits
--  Grade = 'F' THEN 0.0 * Credits
-- ###############################
-- WRITE YOUR SQL HERE


CREATE OR REPLACE FUNCTION calculateGPA (p_StudentID INT) 
RETURN NUMBER IS
    v_TotalPoints NUMBER := 0;
    v_TotalCredits NUMBER := 0;
    v_GPA NUMBER := 0;
BEGIN
    FOR r IN (
        SELECT E.CourseID, E.Grade, C.Credits
        FROM A1_Enrollment E
        JOIN A1_Course C ON E.CourseID = C.CourseID
        WHERE E.StudentID = p_StudentID
    ) LOOP
        CASE r.Grade
            WHEN 'A' THEN v_TotalPoints := v_TotalPoints + (4.0 * r.Credits);
            WHEN 'B' THEN v_TotalPoints := v_TotalPoints + (3.0 * r.Credits);
            WHEN 'C' THEN v_TotalPoints := v_TotalPoints + (2.0 * r.Credits);
            WHEN 'D' THEN v_TotalPoints := v_TotalPoints + (1.0 * r.Credits);
            WHEN 'F' THEN v_TotalPoints := v_TotalPoints + (0.0 * r.Credits);
        END CASE;
        v_TotalCredits := v_TotalCredits + r.Credits;
    END LOOP;

    IF v_TotalCredits > 0 THEN
        v_GPA := v_TotalPoints / v_TotalCredits;
    ELSE
        v_GPA := 0;
    END IF;

    RETURN v_GPA;
END;
/









-- ###############################
--b) Write SQL to use(call)  CalculateGPA function to display the credit of all students enrolled. 
-- The results for the CalculatedGPA function should be named Calculated_GPA
-- ###############################
-- WRITE YOUR SQL HERE


SELECT STUDENTID, calculateGPA(STUDENTID) 
AS Calculated_GPA 
FROM  A1_STUDENT;




-- ###############################
--14) Procedures

--Some database operations are complex that are more suited to use procedures than functions. 
-- This means multiple checks of constraints and possible updating of records, and returning feedback. 
--14.a)	Write a procedure called EnrollStudent that will insert into the enrolment entity only if BOTH the following rules are met:
--      �   A student skill must have the same or higher skill level then the course skill. 
--      �  The procedure can only enroll a student if they are not already enrolled
-- ###############################
-- WRITE YOUR SQL HERE


CREATE OR REPLACE PROCEDURE EnrollStudent (
    p_StudentID IN INT,
    p_CourseID IN INT
) AS
    v_StudentSkill INT;
    v_CourseSkill INT;
    v_EnrollmentCount INT;
BEGIN

    SELECT skill INTO v_StudentSkill
    FROM A1_Student
    WHERE StudentID = p_StudentID;


    SELECT skill INTO v_CourseSkill
    FROM A1_Course
    WHERE CourseID = p_CourseID;

   
    IF v_StudentSkill >= v_CourseSkill THEN
        SELECT COUNT(*) INTO v_EnrollmentCount
        FROM A1_Enrollment
        WHERE StudentID = p_StudentID AND CourseID = p_CourseID;

       
        IF v_EnrollmentCount = 0 THEN
            INSERT INTO A1_Enrollment (StudentID, CourseID, Semester, Grade)
            VALUES (p_StudentID, p_CourseID, 1, NULL);  
            DBMS_OUTPUT.PUT_LINE('Student enrolled successfully.');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Student is already enrolled in this course.');
        END IF;
    ELSE
        DBMS_OUTPUT.PUT_LINE('Student skill is insufficient for this course.');
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Student or Course not found.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('An error occurred: ' || SQLERRM);
END EnrollStudent;
/







--#################################
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--F) Indexes
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--Indexes are  used to speed up performance for a particular queries. 
--15) Speeding up email Search
--Consider a scenario where queries  frequently use email address. 
-- The query used is 
-- select * from student where email='john.doe@university.edu'. 
-- Created an appropriate index to speed up this up .
-- ###############################
-- WRITE YOUR SQL HERE


CREATE INDEX idx_student_email_major ON A1_Student (Email, Major);


-- ###############################
--16) Speeding up joins
--Indexing the foreign key can improve the performance of joins.
-- Create an index that will speed up queries using both the Enrolment and Student entity that use the following query 
-- �select * from student s join enrolment e on s.studentid=e.fkstudentid
-- ###############################
-- WRITE YOUR SQL HERE

CREATE INDEX idx_fk_studentid_enrollment ON A1_Enrollment (StudentID);



-- ###############################
--17) Enforcing  uniqueness
--Indexes can also enforce uniqueness.
--  a)	Insert a non-unique value in the course entity
--  b)	Create a unique index for the primary key for the course entity.
-- ###############################
-- WRITE YOUR SQL HERE


INSERT INTO A1_Course (CourseID, CourseName, Credits, Semester, DepartmentID, FacultyID, Skill)
VALUES (204, 'Introduction to Programming', 3, 1, 1, 1, 1); 


CREATE UNIQUE INDEX idx_unique_course_name ON A1_Course (CourseName, Credits);


-- ###############################
-- c) Now, insert a non-unique value in the course entity and witness the error

INSERT INTO A1_Course (CourseID, CourseName, Credits, Semester, DepartmentID, FacultyID, Skill)
VALUES (205, 'Intro to Programming - New', 3, 1, 1, 1, 1);




--18) composite index
--The system may require composite indexes to improve performance of queries that filter based on multiple attributes. 
--a)	Create a composite index that will speed up this query 
-- Select * from student where major=�Computer  Science� and StudentName=�xxx�
-- ###############################
-- WRITE YOUR SQL HERE


CREATE INDEX idx_student_major_name ON A1_Student (Major, Name);




-- ###############################
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--G) Exception Handling
-----------------------------------------------------------------------------------------------------------------------------------------------------------
--19) preventing duplicate entry
--If a unique constraints is violated an appropriate meaningful error message should be provided. 
--a)	The SQL code below inserts a course record. 
--      Rewrite the code to include appropriate exception handling to show a message when a duplicate course is attempted to be inserted. 
--      The message given should be �A course with this ID already exists�. 
--      There should not be any duplicate course inserted.

-- CREATE OR REPLACE PROCEDURE AddCourse(p_CourseID INT, p_CourseName VARCHAR2, p_Credits INT, p_Semester VARCHAR2, p_DepartmentID INT) 
-- IS
-- BEGIN
--  INSERT INTO Course (CourseID, CourseName, Credits, Semester, DepartmentID)
--    VALUES (p_CourseID, p_CourseName, p_Credits, p_Semester, p_DepartmentID);
--    COMMIT;
-- END;
-- ###############################
-- WRITE YOUR SQL HERE

CREATE OR REPLACE PROCEDURE AddCourse(
    p_CourseID INT,
    p_CourseName VARCHAR2,
    p_Credits INT,
    p_Semester VARCHAR2,
    p_DepartmentID INT
)
IS
BEGIN
    INSERT INTO A1_Course (CourseID, CourseName, Credits, Semester, DepartmentID)
    VALUES (p_CourseID, p_CourseName, p_Credits, p_Semester, p_DepartmentID);
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20001, 'A course with this ID already exists');
END;



-- ###############################
