CREATE DATABASE ViewTask
USE ViewTask
CREATE TABLE Students(
StudentID INT PRIMARY KEY IDENTITY(1,1),
FullName NVARCHAR(20) NOT NULL,
Age INT CHECK (Age > 0),
Email NVARCHAR(100) UNIQUE,
Password NVARCHAR(100) NOT NULL
)

INSERT INTO Students (FullName, Age, Email, Password) VALUES
('Ali Veliyev', 20, 'ali@gmail.com', '12345'),
('Aysel Memmedova', 22, 'aysel@gmail.com', '12345'),
('Rashad Aliyev', 19, 'rashad@gmail.com', '12345'),
('Nigar Hasanli', 21, 'nigar@gmail.com', '12345')

CREATE TABLE StudentMarks (
MarkID INT PRIMARY KEY IDENTITY(1,1),
StudentID INT,
SubjectName NVARCHAR(50),
Mark INT CHECK (Mark BETWEEN 0 AND 100),
ExamDate DATE,
FOREIGN KEY (StudentID) REFERENCES Students(StudentID)
)

INSERT INTO StudentMarks (StudentID, SubjectName, Mark, ExamDate) VALUES
(1, 'Math', 75, '2025-01-10'),
(1, 'Physics', 55, '2025-01-12'),
(2, 'Math', 90, '2025-01-10'),
(2, 'Chemistry', 65, '2025-01-15'),
(3, 'Math', 40, '2025-01-10'),
(3, 'Physics', 70, '2025-01-12'),
(4, 'Math', 85, '2025-01-10'),
(4, 'Chemistry', 50, '2025-01-15')


;CREATE VIEW  vw_StudentMarks AS 
SELECT 
	StudentID,
	SubjectName,
	Mark
FROM StudentMarks
WHERE Mark > 60


SELECT * FROM vw_StudentMarks


;CREATE VIEW vw_StudentFullInfo AS
SELECT 
	s.FullName,
	s.Age,
	sm.SubjectName,
	sm.Mark
FROM StudentMarks sm
JOIN Students s ON sm.StudentID = s.StudentID
WHERE sm.Mark >= 80

SELECT * FROM vw_StudentFullInfo


CREATE PROCEDURE st_RegisterStudent
@fullname NVARCHAR(100),
@age INT,
@email NVARCHAR(100),
@password NVARCHAR(100)
AS 
BEGIN

    IF EXISTS (SELECT 1 FROM Students WHERE Email = @email)
    BEGIN
        PRINT 'Bu email artiq movcuddur!'
        RETURN
    END

    INSERT INTO Students (FullName, Age, Email, [Password])
    VALUES (@fullname, @age, @email, @password)

    SELECT * FROM Students
END

EXEC st_RegisterStudent 
    'Elvin Huseynov', 
    23, 
    'elvin@gmail.com', 
    '12345'


;CREATE VIEW vw_StudentExamCount AS
SELECT 
    s.FullName,
    COUNT(sm.MarkID) AS ExamCount
FROM Students s
JOIN StudentMarks sm ON s.StudentID = sm.StudentID
GROUP BY s.FullName
HAVING COUNT(sm.MarkID) >= 3

SELECT * FROM vw_StudentExamCount

CREATE PROCEDURE st_DeleteStudent
@id INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Students WHERE StudentID = @id)
    BEGIN
        PRINT 'Student tapılmadı'
        RETURN
    END

    DELETE FROM StudentMarks WHERE StudentID = @id
    DELETE FROM Students WHERE StudentID = @id

    SELECT * FROM Students
END

EXEC st_DeleteStudent 1