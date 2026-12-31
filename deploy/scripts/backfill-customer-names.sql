-- ==============================================================================
-- Idempotent, Batched Backfill Script for SQL Server (Zero Table-Lock Pattern)
-- Splits Orders.CustomerName into FirstName and LastName for NULL rows ONLY.
-- NEVER overwrites or erases CustomerName (keeps rollback window intact!).
-- ==============================================================================
SET NOCOUNT ON;

DECLARE @BatchSize INT = 500;
DECLARE @RowsAffected INT = 0;
DECLARE @TotalUpdated INT = 0;
DECLARE @BatchNumber INT = 0;

WHILE (1 = 1)
BEGIN
    UPDATE TOP (@BatchSize) o
    SET
        o.FirstName = COALESCE(
            o.FirstName,
            CASE
                WHEN CHARINDEX(N' ', trimmed.CleanName) > 0
                    THEN LEFT(trimmed.CleanName, CHARINDEX(N' ', trimmed.CleanName) - 1)
                ELSE trimmed.CleanName
            END
        ),
        o.LastName = COALESCE(
            o.LastName,
            CASE
                WHEN CHARINDEX(N' ', trimmed.CleanName) > 0
                    THEN LTRIM(SUBSTRING(trimmed.CleanName, CHARINDEX(N' ', trimmed.CleanName) + 1, LEN(trimmed.CleanName)))
                ELSE N''
            END
        )
    FROM [dbo].[Orders] AS o
    CROSS APPLY (
        SELECT LTRIM(RTRIM(o.[CustomerName])) AS CleanName
    ) AS trimmed
    WHERE o.[FirstName] IS NULL OR o.[LastName] IS NULL;

    SET @RowsAffected = @@ROWCOUNT;
    IF @RowsAffected = 0
        BREAK;

    SET @BatchNumber = @BatchNumber + 1;
    SET @TotalUpdated = @TotalUpdated + @RowsAffected;

    PRINT CONCAT(N'Batch ', @BatchNumber, N': updated ', @RowsAffected, N' rows (running total: ', @TotalUpdated, N').');

    -- Yield briefly between batches to avoid table lock escalation and log spikes
    WAITFOR DELAY '00:00:00.100';
END

PRINT CONCAT(N'BACKFILL_COMPLETE: total_updated_rows=', @TotalUpdated, N', batches=', @BatchNumber);
GO
