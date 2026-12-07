-- Scenarios 53 / 55 clean-up, run by 53-server.ps1 cleanup with both accounts logged out.
--   1. account storage of "admin": removes the items made during the run (key above dbo.X53_save.nMaxItemKey: S22's
--      stack if scenario 53 stopped before step 3) and puts the storage money back to its value before prep;
--   2. deletes $(CharA) and $(CharB) the way the Character server does (p_Char_Delete: bDeleted 1, name "<name>~<date>#<n>",
--      rows stay); their items go with them;
--   3. drops dbo.X53_save.
-- Nothing else needs undoing: prep changed only these two characters. The game log rows (GameLog DB) are kept.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;
USE $(CharDb);
IF OBJECT_ID('dbo.X53_save') IS NULL
BEGIN RAISERROR('dbo.X53_save not found: prep was not run, or the clean-up ran already', 16, 1); RETURN; END
DECLARE @u int, @money bigint, @had bit, @maxkey bigint;
SELECT @u = nUserNo, @money = nUserMoney, @had = bHadRow, @maxkey = nMaxItemKey FROM dbo.X53_save;

BEGIN TRAN;
-- 1. account storage
SELECT i.nStorage, i.nItemKey, i.nItemID AS removed_from_account_storage
  FROM tItem i WHERE i.nOwner = @u AND i.nStorageType = 6 AND i.nItemKey > @maxkey;
DELETE o FROM tItemOptions o JOIN tItem i ON i.nItemKey = o.nItemKey
 WHERE i.nOwner = @u AND i.nStorageType = 6 AND i.nItemKey > @maxkey;
DELETE FROM tItem WHERE nOwner = @u AND nStorageType = 6 AND nItemKey > @maxkey;
IF @had = 1 UPDATE tUserMoney SET nUserMoney = @money WHERE nUserNo = @u;
ELSE DELETE FROM tUserMoney WHERE nUserNo = @u;
COMMIT;
PRINT CONCAT('account storage money back to ', ISNULL(CONVERT(varchar(30), @money), '(no row)'));

-- 2. the test characters
DECLARE @n int, @s nvarchar(40), @r int;
DECLARE cc CURSOR LOCAL FAST_FORWARD FOR
    SELECT nCharNo, sID FROM tCharacter WHERE sID IN (N'$(CharA)', N'$(CharB)') AND bDeleted = 0;
OPEN cc;
FETCH NEXT FROM cc INTO @n, @s;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @r = 4;
    EXEC p_Char_Delete @n, @r OUTPUT;
    PRINT CONCAT(@s, ' (', @n, '): p_Char_Delete returned ', @r, ' (0 = deleted)');
    FETCH NEXT FROM cc INTO @n, @s;
END
CLOSE cc; DEALLOCATE cc;

-- 3. the save table
DROP TABLE dbo.X53_save;

SELECT nCharNo, sID, bDeleted, dDeletedDate
  FROM tCharacter WHERE sID LIKE N'$(CharA)~%' OR sID LIKE N'$(CharB)~%' OR sID IN (N'$(CharA)', N'$(CharB)');
SELECT nUserNo, nUserMoney AS storage_money FROM tUserMoney WHERE nUserNo = @u;
