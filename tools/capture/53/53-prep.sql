-- Scenarios 53 and 55 preparation (capture-scenarios.md §3 "53", "55"). Run by 53-server.ps1 prep, both accounts
-- logged out (clients at the login screen or closed). Turns two characters freshly created in the client into
--   $(CharA) (account "admin")        Warrior (class 3: TwoHandAxe has UseClass 4 = Warrior and above, DemandLv 40),
--                                     level 40, GM 100 (S1), 1 000 cen (scenario 53 step 5 needs 120 to 1 199),
--                                     next to Storage Keeper Raina (RouN 5231,7416; World/NPC.txt)
--   $(CharB) (account "testaccountB") any class, level 40, GM 100 (for &linkto), 400 from A (in sight, Sight 1600)
-- and marks their tutorial done. Also saves what the run changes outside these characters into dbo.X53_save, which
-- 53-cleanup.sql restores: the storage money of account "admin" and the highest item key now in tItem (an item left
-- in the ACCOUNT storage stays after the character is deleted; the clean-up removes those made after this point).
-- Safe to run twice (the save table is kept from the first run).
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LOCK_TIMEOUT 10000;
USE $(CharDb);
DECLARE @a int = (SELECT nCharNo FROM tCharacter WHERE sID = N'$(CharA)' AND bDeleted = 0);
DECLARE @b int = (SELECT nCharNo FROM tCharacter WHERE sID = N'$(CharB)' AND bDeleted = 0);
IF @a IS NULL OR @b IS NULL
BEGIN RAISERROR('$(CharA) or $(CharB) not found: create them in the client first (A: Fighter on admin, B: any class on testaccountB)', 16, 1); RETURN; END
DECLARE @ca tinyint = (SELECT nClass FROM tCharacterShape WHERE nCharNo = @a);
IF @ca NOT BETWEEN 1 AND 5
BEGIN RAISERROR('$(CharA) must be a Fighter (class 1-5): delete and create again', 16, 1); RETURN; END
DECLARE @ua_no int = (SELECT nUserNo FROM tCharacter WHERE nCharNo = @a);
DECLARE @ub_no int = (SELECT nUserNo FROM tCharacter WHERE nCharNo = @b);

-- the two characters must sit on the two named accounts (skipped when the account DB has another name)
IF DB_ID(N'$(AccountDb)') IS NOT NULL
BEGIN
    DECLARE @ua nvarchar(40), @ub nvarchar(40);
    EXEC sp_executesql N'SELECT @x = sUserID FROM [$(AccountDb)].dbo.tUser WHERE nUserNo = @n',
         N'@n int, @x nvarchar(40) OUTPUT', @n = @ua_no, @x = @ua OUTPUT;
    EXEC sp_executesql N'SELECT @x = sUserID FROM [$(AccountDb)].dbo.tUser WHERE nUserNo = @n',
         N'@n int, @x nvarchar(40) OUTPUT', @n = @ub_no, @x = @ub OUTPUT;
    IF ISNULL(@ua, N'') <> N'admin' OR ISNULL(@ub, N'') <> N'testaccountB'
    BEGIN RAISERROR('$(CharA) must be on account admin, $(CharB) on testaccountB', 16, 1); RETURN; END
END
ELSE PRINT 'account DB $(AccountDb) not found: account check skipped (-AccountDb <name>)';

BEGIN TRAN;
IF OBJECT_ID('dbo.X53_save') IS NULL
BEGIN
    SELECT @ua_no AS nUserNo,
           (SELECT nUserMoney FROM tUserMoney WHERE nUserNo = @ua_no) AS nUserMoney,
           CASE WHEN EXISTS (SELECT 1 FROM tUserMoney WHERE nUserNo = @ua_no) THEN 1 ELSE 0 END AS bHadRow,
           (SELECT ISNULL(MAX(nItemKey), 0) FROM tItem) AS nMaxItemKey,
           GETDATE() AS dSaved
      INTO dbo.X53_save;
    PRINT 'saved account storage money and the highest item key in dbo.X53_save';
END
ELSE PRINT 'dbo.X53_save exists (kept from the first prep run)';

UPDATE tCharacter
   SET nAdminLevel = 100, nLevel = 40, nExp = 1389279, nMoney = 1000, nPKCount = 0,
       sLoginZone = 'RouN', nLoginZoneX = 5300, nLoginZoneY = 7450
 WHERE nCharNo = @a;
UPDATE tCharacter
   SET nAdminLevel = 100, nLevel = 40, nExp = 1389279, nPKCount = 0,
       sLoginZone = 'RouN', nLoginZoneX = 5700, nLoginZoneY = 7450
 WHERE nCharNo = @b;
UPDATE tCharacterShape SET nClass = 3 WHERE nCharNo = @a;

-- tutorial done (nState 2, as the "skip" path of 0x1112 writes it): the WM does not ask at the first login
DECLARE @r int;
IF OBJECT_ID('dbo.usp_Tutorial_setCharInfo') IS NOT NULL
BEGIN
    EXEC usp_Tutorial_setCharInfo @ua_no, @a, 2, 0, @r OUTPUT;
    EXEC usp_Tutorial_setCharInfo @ub_no, @b, 2, 0, @r OUTPUT;
END
ELSE PRINT 'no usp_Tutorial_setCharInfo in this DB: answer the tutorial question at the first login with "skip"';
COMMIT;
PRINT 'prep done: $(CharA) Warrior 40, GM 100, 1000 cen, next to Storage Keeper Raina; $(CharB) level 40, GM 100, 400 away';

SELECT c.nCharNo, c.nUserNo, c.sID, c.nLevel, s.nClass, c.nAdminLevel, c.nMoney, c.sLoginZone, c.nLoginZoneX, c.nLoginZoneY
  FROM tCharacter c JOIN tCharacterShape s ON s.nCharNo = c.nCharNo
 WHERE c.nCharNo IN (@a, @b);
SELECT * FROM dbo.X53_save;
