-- ==============================================================================
-- Idempotent SQL Server Least-Privilege Bootstrap Script (Lesson 08 Baseline)
-- Creates TicketFlowDb + tf_migrator (db_owner) + tf_app_user (DML read/write ONLY)
-- Run with sqlcmd -v MIGRATOR_PWD="..." APP_PWD="..." -b -i init-db-users.sql
-- ==============================================================================
IF DB_ID(N'TicketFlowDb') IS NULL
BEGIN
    CREATE DATABASE [TicketFlowDb];
END
GO

IF SUSER_ID(N'tf_migrator') IS NULL
BEGIN
    CREATE LOGIN [tf_migrator] WITH PASSWORD = N'$(MIGRATOR_PWD)', CHECK_POLICY = ON;
END
GO

-- Required for RESTORE VERIFYONLY (without granting sysadmin!)
IF IS_SRVROLEMEMBER(N'dbcreator', N'tf_migrator') = 0
BEGIN
    ALTER SERVER ROLE [dbcreator] ADD MEMBER [tf_migrator];
END
GO

IF SUSER_ID(N'tf_app_user') IS NULL
BEGIN
    CREATE LOGIN [tf_app_user] WITH PASSWORD = N'$(APP_PWD)', CHECK_POLICY = ON;
END
GO

USE [TicketFlowDb];
GO

IF DATABASE_PRINCIPAL_ID(N'tf_migrator') IS NULL
BEGIN
    CREATE USER [tf_migrator] FOR LOGIN [tf_migrator];
    ALTER ROLE [db_owner] ADD MEMBER [tf_migrator];
END
GO

IF DATABASE_PRINCIPAL_ID(N'tf_app_user') IS NULL
BEGIN
    CREATE USER [tf_app_user] FOR LOGIN [tf_app_user];
    ALTER ROLE [db_datareader] ADD MEMBER [tf_app_user];
    ALTER ROLE [db_datawriter] ADD MEMBER [tf_app_user];
END
GO
