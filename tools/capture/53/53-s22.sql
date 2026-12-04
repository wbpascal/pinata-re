-- Setup S22 (capture-scenarios.md §8.23) for scenario 53. Run by 53-server.ps1 s22 with account "admin" at the
-- login screen, after 53-setupA.txt made the three stacks of item 3203 (Q_HpPotion10: x50, x40, x20).
-- Moves the x20 from the inventory of $(CharA) into the first free cell of the account storage, which the game
-- itself refuses (0x300C {0x24A}). No save table: scenario 53 step 3 moves the stack back, and 53-cleanup.sql
-- removes it from the account storage if the run stopped before that (its key is above dbo.X53_save.nMaxItemKey).
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;
USE $(CharDb);
DECLARE @c int, @u int;
SELECT @c = nCharNo, @u = nUserNo FROM tCharacter WHERE sID = N'$(CharA)' AND bDeleted = 0;
IF @c IS NULL BEGIN RAISERROR('$(CharA) not found', 16, 1); RETURN; END
IF EXISTS (SELECT 1 FROM tItem WHERE nOwner = @u AND nStorageType = 6 AND nItemID = 3203)
BEGIN RAISERROR('an item 3203 is in the account storage already: s22 ran before', 16, 1); RETURN; END

-- the x20: the one stack of item 3203 in the inventory (type 9) whose lot option is 20
DECLARE @n int, @key bigint;
SELECT @n = COUNT(*), @key = MAX(i.nItemKey)
  FROM tItem i
 WHERE i.nOwner = @c AND i.nStorageType = 9 AND i.nItemID = 3203
   AND EXISTS (SELECT 1 FROM tItemOptions o WHERE o.nItemKey = i.nItemKey AND o.nOptionType IN (1, 2, 3) AND o.nOptionData = 20);
IF ISNULL(@n, 0) <> 1
BEGIN RAISERROR('expected exactly one x20 stack of item 3203 in the inventory of $(CharA): type 53-setupA.txt first (found %d)', 16, 1, @n); RETURN; END

-- first free account-storage cell (cells 0 to 35 = the first page)
DECLARE @cell smallint = 0;
WHILE EXISTS (SELECT 1 FROM tItem WHERE nOwner = @u AND nStorageType = 6 AND nStorage = @cell) SET @cell += 1;
IF @cell > 35 BEGIN RAISERROR('the first account-storage page of admin is full: empty a cell in the game first', 16, 1); RETURN; END

UPDATE tItem SET nOwner = @u, nStorageType = 6, nStorage = @cell WHERE nItemKey = @key AND nOwner = @c AND nStorageType = 9;
IF @@ROWCOUNT <> 1 BEGIN RAISERROR('the move changed no row', 16, 1); RETURN; END
PRINT CONCAT('S22 done: item key ', @key, ' (3203 x20) is in account-storage cell ', @cell, ' of user ', @u);
