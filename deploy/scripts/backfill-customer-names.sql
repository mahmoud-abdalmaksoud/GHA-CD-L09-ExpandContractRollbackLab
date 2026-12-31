-- ==============================================================================
-- TODO (Milestone 1 - Phase 2 Backfill / Student Implementation Required!)
-- Idempotent, Batched Backfill Script for SQL Server (Zero Table-Lock Pattern)
--
-- Requirements:
--   1. Split existing Orders.CustomerName into FirstName and LastName for all rows
--      where FirstName IS NULL OR LastName IS NULL.
--   2. Execute in small batches (e.g., UPDATE TOP (500) ...) inside a WHILE loop
--      with a short WAITFOR DELAY '00:00:00.100' between batches to avoid table locks
--      and transaction log spikes in SQL Server.
--   3. Handle edge cases gracefully:
--      - Single-word names (e.g. 'Madonna' -> FirstName='Madonna', LastName='')
--      - Multi-space names (e.g. 'Ahmed Mohamed Hassan' -> FirstName='Ahmed', LastName='Mohamed Hassan')
--   4. Must be 100% IDEMPOTENT (running it twice updates 0 rows on the second run).
--   5. Must NEVER overwrite or erase CustomerName (keep rollback window intact!).
-- ==============================================================================

-- TODO: Implement batched WHILE (1 = 1) UPDATE TOP (500) loop here.
PRINT 'TODO: Implement batched backfill-customer-names.sql in Milestone 1!';
GO
