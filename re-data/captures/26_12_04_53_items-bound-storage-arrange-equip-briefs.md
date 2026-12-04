Scenarios 53 and 55 (docs/plan/capture-scenarios.md §3 "53", "55"), one capture
- recorded on the server PC by tools/capture/53/53-server.ps1 capture-start (dumpcap, loopback + LAN, filter of capture-guide.md)
- rename this file and pass -Name to every 53-server.ps1 call if the recording day is not 2026-12-04
- account A: "admin", character "X53A" (created in the client as Fighter; Warrior 40 / GM 100 / 1 000 cen by prep), world ______
- account B: "testaccountB", character "X53B" (any class; level 40 / GM 100 by prep); logs in only at scenario 55 step 3
- server DB readings: <name>-db.txt (snapshots "after prep", "after s22", "after step 3", "before arrange", "after arrange", "after logout")
- write the clock time (hh:mm:ss) of every step and every message text the client shows; "nothing" is an answer too
- do not click any NPC other than the one named in the step while a shop or storage window is open (P02-B31)

Before the capture
- server: .\53-server.ps1 prep ; output: X53A class 3 level 40 GM 100 money 1000? ______ ; X53B level 40 GM 100? ______
- A logged in, 53-setupA.txt typed (gmtype or by hand); cells: 0 Warrior's HP Potion x50, 1 x40, 2 x20, 3 HP Potion (Tier 2) x10? ______
- A logged out to the login screen; server: .\53-server.ps1 s22 ; output "S22 done ... account-storage cell ___"
- server: .\53-server.ps1 capture-start ; both interfaces capturing? ______

Scenario 53
Step 1 (time ______): A logged in, opened Storage Keeper Raina. Storage shows the x20 in cell ___? ______ (if not shown: write it and go to step 5)
- dragged the storage x20 onto the inventory x50 -> message: ______________________ ; anything moved? ______
Step 2 (time ______): &makeitem ShortSword until the inventory is full (___ times; the last one got no item)
- dragged the storage x20 onto the inventory x40 -> message: ______________________ ; anything moved? ______
Step 3 (time ______): dropped / sold the filler in inventory cell ___ (OK in the menu), then dragged the storage x20 onto the x40
- result: x20 now in inventory cell ___ (expected: the emptied cell) ; x40 still 40? ______ ; message: ______
- server: .\53-server.ps1 snapshot -Label "after step 3" (stands in for the cells of scenario 53 step 4's check)
- then A typed &cleariv and &makeitem LowHpPotion -l10 (the fillers and the bound stacks are gone; step 5 needs the x10)
Step 5 (time ______): at an item merchant (name ______) sold the HP Potion (Tier 2) x10 ; purse now ______ (must be 120 to 1 199)
- bought the x10 back from the buy-back tab -> message: ______________________ ; purse after ______ ; entry still listed? ______
Step 6 (time ______): &getmoney 100000 ; at the healer (name ______) bought 1 HP stone and confirmed a second purchase as fast as possible
- stones before ___ after ___ ; message for the second: ______________________ ; could the dialog be confirmed twice before the first answer? ______

Scenario 55
Setup (time ______): 53-setup55.txt typed ; server: .\53-server.ps1 snapshot -Label "before arrange"
- cells before: ____________________________________________________________
Step 1 (time ______): pressed the arrange button once -> cells after: ____________________________________________________________
- x7 and x12 stacks merged? ______ ; message: ______ ; server: snapshot -Label "after arrange"
- second press (time ______) -> ______ ; third press within 5 s (time ______) -> message: ______________________
Step 2 (time ______): dragged a Leather Boots out, Cancel -> message: ______ ; boots still in cell ___? ______
Step 3 (time ______): B logged in (sees A? ______), B typed &linkto RouN 9000 7450
- A dropped Leather Boots at ______ ; B typed &linkto RouN 5700 7450 at ______ (inside 20 s) ; B sees the boots? ______ ; B clicked them -> message: ______
- A picked up, dropped again at ______ , waited 25 s ; B away and back at ______ ; B clicked them (do NOT pick up: cancel by walking away) -> ______ ; A picked up
Step 4 (time ______): A dropped the boots, ran about 500 units away, clicked them -> walked there by itself? ______ ; message: ______
Step 5 (time ______): A dropped the boots, typed &dimension 1 -> boots still shown to A? ______ ; clicked -> message: ______ ; &dimension 0 ; picked up? ______
Step 6: B in sight of A. A, 5 s apart (time of each):
- equipped Short Sword ______ ; B sees it? ______      - equipped Wooden Shield ______ ; B sees it? ______
- unequipped the shield ______ ; B sees it? ______     - equipped the shield again ______
- equipped Two Handed Axe ______ ; sword to cell ___ , shield to cell ___ ; B sees axe, no shield? ______
- unequipped the axe ______ ; B sees empty hands? ______
- B away (&linkto RouN 9000 7450) and back ______ ; A equipped sword and shield ______ ; B away and back ______ ; B sees sword and shield? ______

End (scenario 53 step 4)
- B quit to the login screen at ______ ; A quit to the login screen at ______ (countdown 10 s) ; waited 30 s ; capture stopped (Ctrl+C in the dumpcap window) at ______
- server: .\53-server.ps1 cleanup -Dest <folder of this file>
