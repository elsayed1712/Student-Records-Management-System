CREATE DATABASE SRMS_DB;
GO
USE SRMS_DB;
GO

CREATE MASTER KEY
ENCRYPTION BY PASSWORD = '123';

CREATE CERTIFICATE SRMS_Certificate
WITH SUBJECT = 'SRMS Data Encryption Certificate';

CREATE SYMMETRIC KEY SRMS_AES_Key
WITH ALGORITHM = AES_256
ENCRYPTION BY CERTIFICATE SRMS_Certificate;

-- الجداول

CREATE TABLE Users (
    Username VARBINARY(256) PRIMARY KEY,
    PasswordHash VARBINARY(256) NOT NULL,
    Role NVARCHAR(20) NOT NULL,
    ClearanceLevel INT NOT NULL
);


CREATE TABLE Student (
    StudentID VARBINARY(256) PRIMARY KEY,
    FullName NVARCHAR(100),
    Email NVARCHAR(100),
    Phone VARBINARY(256),
    DOB DATE,
    Department NVARCHAR(50),
    ClearanceLevel INT
);


CREATE TABLE Instructor (
    InstructorID INT PRIMARY KEY,
    FullName NVARCHAR(100),
    Email NVARCHAR(100),
    ClearanceLevel INT
);


CREATE TABLE Course (
    CourseID INT PRIMARY KEY,
    CourseName NVARCHAR(100),
    Description NVARCHAR(MAX),
    PublicInfo NVARCHAR(MAX)
);


CREATE TABLE Grades (
    GradeID INT PRIMARY KEY,
    StudentID VARBINARY(256),
    CourseID INT,
    GradeValue VARBINARY(256),
    DateEntered DATETIME
);


CREATE TABLE Attendance (
    AttendanceID INT PRIMARY KEY,
    StudentID VARBINARY(256),
    CourseID INT,
    Status BIT,
    DateRecorded DATETIME
);






