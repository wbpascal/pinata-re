-- Scenarios 53 / 55: what the DB holds for the two characters and the account storage of A (53-server.ps1 snapshot /
-- prep / s22 / cleanup). Items are written by the Character server as each request runs, so a snapshot taken while
-- online is right for tItem / tItemOptions; money and position of an online character lag behind (take the last one
-- at the login screen). Checks: S22's stack (nStorageType 6, nOwner = nUserNo) and its cell after scenario 53
-- step 3; the rows the auto-arrange moved (scenario 55 step 1: snapshots before and after); equipped rows (type 8).
SET NOCOUNT ON;
SET LOCK_TIMEOUT 10000;
USE $(CharDb);
SELECT N'$(Label)' AS snapshot, CONVERT(varchar(12), GETDATE(), 114) AS db_time;
SELECT c.nCharNo, c.nUserNo, c.sID, c.nLevel, s.nClass, c.nAdminLevel, c.nMoney, c.sLoginZone, c.nLoginZoneX, c.nLoginZoneY
  FROM tCharacter c JOIN tCharacterShape s ON s.nCharNo = c.nCharNo
 WHERE c.sID IN (N'$(CharA)', N'$(CharB)') AND c.bDeleted = 0;
DECLARE @u int = (SELECT nUserNo FROM tCharacter WHERE sID = N'$(CharA)' AND bDeleted = 0);
SELECT nUserNo, nUserMoney AS storage_money FROM tUserMoney WHERE nUserNo = @u;

-- inventory (9), equipped (8), everything else of both characters, and the account storage of A (6, owner = user number)
SELECT i.nOwner, i.nStorageType, i.nStorage, i.nItemKey, i.nItemID, i.nFlags,
       (SELECT TOP 1 o.nOptionData FROM tItemOptions o
         WHERE o.nItemKey = i.nItemKey AND o.nOptionType IN (1, 2, 3) ORDER BY o.nOptionType) AS lot
  FROM tItem i
 WHERE i.nOwner IN (SELECT nCharNo FROM tCharacter WHERE sID IN (N'$(CharA)', N'$(CharB)') AND bDeleted = 0)
    OR (i.nOwner = @u AND i.nStorageType = 6)
 ORDER BY i.nOwner, i.nStorageType, i.nStorage;
