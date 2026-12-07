Scenarios 53 and 55 (docs/plan/capture-scenarios.md §3 "53", "55"), one capture
- recorded on the server PC by tools/capture/53/53-server.ps1 capture-start (dumpcap, loopback + LAN, filter of capture-guide.md)
- rename this file and pass -Name to every 53-server.ps1 call if the recording day is not 2026-12-04
- account A: "admin", character "X53A" (created in the client as Fighter; Warrior 40 / GM 100 / 1 000 cen by prep), world Enid
- account B: "testaccountB", character "X53B" (any class; level 40 / GM 100 by prep); logs in only at scenario 55 step 3
- server DB readings: <name>-db.txt (snapshots "after prep", "after s22", "after step 3", "before arrange", "after arrange", "after logout")
- write the clock time (hh:mm:ss) of every step and every message text the client shows; "nothing" is an answer too
- do not click any NPC other than the one named in the step while a shop or storage window is open (P02-B31)

Before the capture
- server: .\53-server.ps1 prep ; output: X53A class 3 level 40 GM 100 money 1000? yes ; X53B level 40 GM 100? yes
- A logged in, 53-setupA.txt typed (gmtype or by hand); cells: 0 Warrior's HP Potion x50, 1 x40, 2 x20, 3 HP Potion (Tier 2) x10? yes
- A logged out to the login screen; server: .\53-server.ps1 s22 ; output "S22 done: item key 120529236525318144 (3203 x20) is in account-storage cell 3 of user 103"
- server: .\53-server.ps1 capture-start ; both interfaces capturing? yes

Scenario 53
Step 1: A logged in, opened Storage Keeper Raina. Storage shows the x20 in cell 3 (0-based indexing)? yes
- dragged the storage x20 onto the inventory x50 -> message: nothing ; anything moved? no
  - Note: All `Q_HpPotion10` were gone from the inventory after they were prepped manually before the capture started. A log out was performed previous to the capture start.
Step 2: &makeitem ShortSword until the inventory is full (some Q_HpPotion10 got mixed into it as well)
- dragged the storage x20 onto the inventory x40 -> message: Failed to move item ; anything moved? no
Step 3: dropped the filler in inventory cell (OK in the menu), then dragged the storage x20 onto the x40
- result: x20 now in inventory cell 5 (expected: the emptied cell) ; x40 still 40? yes ; message: nothing
- server: .\53-server.ps1 snapshot -Label "after step 3" (stands in for the cells of scenario 53 step 4's check)
- then A typed &cleariv and &makeitem LowHpPotion -l10 (the fillers and the bound stacks are gone; step 5 needs the x10)
Step 5: at an item merchant (name Blacksmith James) sold the HP Potion (Tier 2) x10 ; purse now 2200 (Sold a single one first, then the remaining 9 as a batch)
- bought the x10 back from the buy-back tab -> message: nothing ; purse after 1000 ; entry still listed? no
Step 6: &getmoney 100000 ; at the healer (name Healer Julia) bought 1 HP stone and confirmed a second purchase as fast as possible
- stones before 15 after 17 ; message for the second: nothing ; could the dialog be confirmed twice before the first answer? no dialog when purchasing HP stones

Scenario 55
Setup: 53-setup55.txt typed ; server: .\53-server.ps1 snapshot -Label "before arrange"
- cells before: 7 (order as created through setup)
Step 1: pressed the arrange button once -> cells after: 6 (Hp Potion x 19, Short Sword, Two Handed Axe, Wooden Shield, Leather Boots, Leather Boots)
- x7 and x12 stacks merged? yes ; message: Inventory has been organized. The organizing function can not be used again for 5 sec. ; server: snapshot -Label "after arrange"
- second press -> Inventory has been organized. The organizing function can not be used again for 5 sec. ; third press within 5 s -> message: An unidentified error code has occurred.: 12457
Step 2: dragged a Leather Boots out, Cancel -> message: nothing ; boots still in cell 4? yes
Step 3: B logged in (sees A? no), B typed &linkto RouN 5000 8950 -> teleported
- Note: There was some experimentation necessary to find the correct coordinates that would not force a disconnect
- A dropped Leather Boots ; B typed &linkto RouN 7000 8950 (inside 20 s) ; B sees the boots? yes ; B clicked them -> message: You do not have the right to pick up the item
- A picked up, dropped again , waited 25 s ; B away and back ; B clicked them (do NOT pick up: cancel by walking away) -> no confirmation, picked up immediately by B
Step 4: B dropped the boots, ran about 500 units away, clicked them -> walked there by itself? yes ; message: Leather Boots (a) has been obtained
Step 5: B dropped the boots, typed &dimension 1 -> boots still shown to A (without moving)? yes ; clicked -> message: Failed to obtain item ; &dimension 0 ; picked up? yes
Step 6: B in sight of A. A, 5 s apart (time of each):
- equipped Short Sword yes ; B sees it? yes      - equipped Wooden Shield yes ; B sees it? yes
- unequipped the shield yes ; B sees it? yes     - equipped the shield again yes
- equipped Two Handed Axe yes ; sword to cell 2 , shield to cell 1 ; B sees axe, no shield? yes
- unequipped the axe yes ; B sees empty hands? yes
- B away (&linkto RouN 7000 7450) and back yes ; A equipped sword and shield yes ; B away and back yes ; B sees sword and shield? yes

End (scenario 53 step 4)
- B quit to the login screen ; A quit to the login screen (countdown 10 s) ; waited 30 s ; capture stopped (Ctrl+C in the dumpcap window)
- server: .\53-server.ps1 cleanup -Dest <folder of this file>
