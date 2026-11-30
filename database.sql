-- Employee Leave Management System schema (MySQL 8+)
-- Run this once before starting the NestJS API.
CREATE DATABASE IF NOT EXISTS employee_leave_management
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE employee_leave_management;

CREATE TABLE IF NOT EXISTS employees (
  EmployeeID INT NOT NULL AUTO_INCREMENT,
  FirstName VARCHAR(50) NOT NULL,
  LastName VARCHAR(50) NOT NULL,
  Email VARCHAR(100) NOT NULL,
  `Password` VARCHAR(255) NOT NULL,
  Department VARCHAR(100) NOT NULL,
  Position VARCHAR(100) NOT NULL,
  Role VARCHAR(20) NOT NULL DEFAULT 'Employee',
  PRIMARY KEY (EmployeeID),
  UNIQUE KEY UQ_employees_Email (Email)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS leave_types (
  LeaveTypeID INT NOT NULL AUTO_INCREMENT,
  LeaveTypeName VARCHAR(50) NOT NULL,
  Description TEXT NULL,
  MaxDays INT NOT NULL,
  PRIMARY KEY (LeaveTypeID),
  UNIQUE KEY UQ_leave_types_LeaveTypeName (LeaveTypeName)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS leave_requests (
  LeaveRequestID INT NOT NULL AUTO_INCREMENT,
  EmployeeID INT NOT NULL,
  LeaveTypeID INT NOT NULL,
  StartDate DATE NOT NULL,
  EndDate DATE NOT NULL,
  Reason TEXT NOT NULL,
  RequestDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  PRIMARY KEY (LeaveRequestID),
  KEY IDX_leave_requests_EmployeeID (EmployeeID),
  KEY IDX_leave_requests_LeaveTypeID (LeaveTypeID),
  CONSTRAINT FK_leave_requests_employee FOREIGN KEY (EmployeeID)
    REFERENCES employees (EmployeeID) ON DELETE RESTRICT ON UPDATE NO ACTION,
  CONSTRAINT FK_leave_requests_type FOREIGN KEY (LeaveTypeID)
    REFERENCES leave_types (LeaveTypeID) ON DELETE RESTRICT ON UPDATE NO ACTION
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS approvals (
  ApprovalID INT NOT NULL AUTO_INCREMENT,
  LeaveRequestID INT NOT NULL,
  ApproverID INT NOT NULL,
  Decision VARCHAR(20) NOT NULL,
  Comments TEXT NULL,
  ApprovalDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (ApprovalID),
  KEY IDX_approvals_LeaveRequestID (LeaveRequestID),
  KEY IDX_approvals_ApproverID (ApproverID),
  CONSTRAINT FK_approvals_leave_request FOREIGN KEY (LeaveRequestID)
    REFERENCES leave_requests (LeaveRequestID) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT FK_approvals_approver FOREIGN KEY (ApproverID)
    REFERENCES employees (EmployeeID) ON DELETE RESTRICT ON UPDATE NO ACTION
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notifications (
  NotificationID INT NOT NULL AUTO_INCREMENT,
  EmployeeID INT NOT NULL,
  LeaveRequestID INT NOT NULL,
  Message VARCHAR(255) NOT NULL,
  DateSent DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  IsRead TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (NotificationID),
  KEY IDX_notifications_EmployeeID (EmployeeID),
  KEY IDX_notifications_LeaveRequestID (LeaveRequestID),
  CONSTRAINT FK_notifications_employee FOREIGN KEY (EmployeeID)
    REFERENCES employees (EmployeeID) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT FK_notifications_leave_request FOREIGN KEY (LeaveRequestID)
    REFERENCES leave_requests (LeaveRequestID) ON DELETE CASCADE ON UPDATE NO ACTION
) ENGINE=InnoDB;

-- Optional starter leave types:
INSERT IGNORE INTO leave_types (LeaveTypeName, Description, MaxDays) VALUES
  ('Vacation', 'Annual vacation leave', 15),
  ('Sick', 'Sick leave', 10),
  ('Emergency', 'Emergency leave', 5);
