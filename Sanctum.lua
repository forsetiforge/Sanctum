-- Sanctum v0.4.3.16 -- cross-character viewer for WoW Classic Era
--
-- v0.4.3.16 refinement (2026-08-19):
--   * Bags tab: "N bag" pluralises to "N bags" when N != 1. Operator
--     flagged "32 bag" reading wrong (should be "32 bags"; "1 bag"
--     stays singular; "0 bags" per English convention). Fixed in two
--     places: the roster slots column ("32 bag" fallback when neither
--     bank nor mail is captured) and the selected-character header
--     ("Trishya -- 45 bag / 32 bank / 6 mail" -> "Trishya -- 45 bags
--     / 32 bank / 6 mail"). "bank" and "mail" stay singular -- they're
--     location mass-nouns and "32 banks" / "6 mails" would read as
--     "32 separate bank institutions" / "6 mail messages", not the
--     item count meaning. No new module-scope locals.
--
-- v0.4.3.15 refinement (2026-08-19):
--   * Upgrades tab: the equipped-item line in each slot's section header
--     ("Shoulder (equipped: Hillman's Shoulders, ilvl 26)") is now a
--     mouse-capturing row too. Hovering the section header shows the
--     equipped item's GameTooltip -- symmetric with the candidate rows
--     below and matches the operator's mental model of "hover any item
--     name on this tab to inspect it." Same up-and-right cursor anchor
--     (WV-D-052) applies. Empty slots ("no item equipped") stay as
--     plain FontStrings -- nothing to tooltip. Same link-parsed-name
--     preference (WV-D-053) applied to the equipped name so
--     random-suffix equipped items match their tooltip.
--     No new module-scope locals -- reuses the addItemRow pool from
--     WV-D-049/WV-D-050.
--
-- v0.4.3.14 refinement (2026-08-19):
--   * Random-suffix item names round-trip. Vanilla items with a random
--     enchant ("Conjurer's Mantle of the Owl", "Conjurer's Mantle of the
--     Whale") share one itemID and differentiate via a suffixID inside
--     the itemLink. GetItemInfo(itemID) returns only the base name
--     ("Conjurer's Mantle") so the Upgrades tab was showing "Conjurer's
--     Mantle" on two rows whose tooltips said "of the Owl" and "of the
--     Whale" respectively -- operator caught it. Fix on both sides:
--       (a) RenderUpgrades row rendering prefers the display name embedded
--           in c.item.link's "|h[Bracket Name]|h" over the stored
--           c.item.name -- so old captured data displays correctly right
--           now without a re-visit.
--       (b) CaptureBags / CaptureBank / CaptureMail now call
--           GetItemInfo(link or itemID) rather than GetItemInfo(itemID),
--           so future captures store the full name directly.
--     CaptureEquipped was already using GetItemInfo(link) (equipped items
--     have their link handy via GetInventoryItemLink), so the equipped
--     section header text was already correct.
--     No new module-scope locals -- respects the WV-D-046 / WV-D-050
--     budget rule. Inline `link:match("|h%[(.-)%]|h")` at the render site
--     avoids the temptation to add a shared helper function that would.
--
-- v0.4.3.13 refinement (2026-08-19):
--   * Upgrades tab tooltip anchoring: dock the tooltip's BOTTOMLEFT
--     corner at the cursor tip (was ANCHOR_CURSOR in v0.4.3.12, which
--     put the tooltip's TOPLEFT at the cursor -- so it extended DOWN and
--     covered the item rows below the one being hovered). Operator asked
--     for "left bottom corner at the cursor tip so it opens a bit to the
--     right without covering much of the list."
--     Implementation: ANCHOR_NONE + manual SetPoint from
--     GetCursorPosition, scaled through UIParent:GetEffectiveScale, with
--     a small +4 px offset so the tooltip doesn't sit exactly on the
--     cursor tip. Tooltip now opens UP-and-RIGHT from the pointer,
--     covering only screen area above-right of the row.
--     No new module-scope locals -- respects the WV-D-046 / WV-D-050 rule.
--
-- v0.4.3.12 refinements (2026-08-19):
--   * Upgrades tab: tooltip now anchors to the cursor (ANCHOR_CURSOR).
--     Was ANCHOR_RIGHT on the row, which parked the tooltip at the row's
--     right edge -- and since candidate rows span nearly the whole frame
--     width, the tooltip landed at the far-right of the Sanctum window,
--     well away from the item name the operator was hovering. Cursor
--     anchor reads as "this item" and matches what many popular Vanilla
--     addons do for wide-row lists.
--   * Upgrades tab: candidate row quality color now correct for bag /
--     bank items. CaptureBags and CaptureBank weren't storing `quality`
--     (only mail did), so a bank-sourced Crystal Starfire Medallion --
--     Uncommon (green) -- rendered in white because `c.item.quality` was
--     nil and the fallback is `quality=1` (Common). Two-part fix:
--       (a) RenderUpgrades scan now backfills quality via GetItemInfo,
--           same shape as the existing equipLoc/ilvl/minLevel backfill
--           from WV-D-039 -- so old captured data displays correctly
--           without needing a re-capture.
--       (b) CaptureBags + CaptureBank now store quality at capture time
--           (via GetItemInfo's 3rd return, with info.quality fallback).
--           Additive per WV-B-004. New captures don't need the backfill.
--     Row color formula updated: `c.quality or c.item.quality or 1`.
--     No new module-scope locals -- respects the WV-D-046 / WV-D-050
--     budget rule.
--
-- v0.4.3.11 fix (2026-08-19):
--   * v0.4.3.10 shipped the Upgrades tooltip feature with a new module-
--     scope local (`upItemRowPool`) plus a new module-scope function
--     (`local function GetUpItemRow`). Both count against Lua 5.1's 200-
--     local-per-function limit (WV-D-046). The main chunk was too close
--     to the ceiling and the addon failed to load with the same error as
--     v0.4.3.6 did: "Sanctum.lua:4259: main function has more than 200
--     local variables". Second time this session -- confirms `WV-D-046`
--     is a real, recurring constraint and Sanctum needs to treat the
--     budget as strict from here on.
--     Fix: pool now lives on `upChild` as a field (`upChild.rowPool`) --
--     persists across renders without consuming a module-scope local,
--     because `upChild` is already module-scope. The factory (renamed
--     `getRow`) is a nested function inside `RenderUpgrades`. Net delta
--     from the tooltip feature: ZERO module-scope locals.
--     GENERAL RULE tightened (candidate for `WV-B-007` next time it
--     recurs): **new pools and factories in Sanctum go inside the
--     function that consumes them, with the pool attached to an
--     existing module-scope frame as a field for persistence** -- not at
--     module scope. Any exception must call out the local-budget impact
--     explicitly at the decision-log entry.
--
-- v0.4.3.10 refinement (2026-08-19):
--   * Upgrades tab: candidate item rows are now mouse-capturing Buttons.
--     Hovering a row shows the standard WoW GameTooltip via
--     GameTooltip:SetHyperlink -- same UX as hovering an item in bags:
--     name, quality, stats, requirements, sell price. Shift-click drops
--     the itemLink into an open chat editbox (Blizzard's
--     HandleModifiedItemClick covers the modifier logic across chat /
--     search box / mail attachment slot). Left stripe of the hovered row
--     subtly lights up so the cursor's target is obvious.
--     Preferred link source is the captured itemLink (carries enchant /
--     gem / suffix data); falls back to bare "item:<id>" when the capture
--     missed the link (e.g. old data before v0.1.9).
--     Section headers and summary lines stay as plain non-interactive
--     FontStrings -- nothing to tooltip there.
--     New file-scope local: `upItemRowPool` (1 local; fits well within
--     the WV-D-046 200-local budget after v0.4.3.7 freed ~4 slots).
--     Same UX could later extend to Bags-tab item cells (currently they
--     have hover-tooltip already via the cell pool) and Reagents-tab
--     reagent name cells -- deferred unless the operator asks.
--
-- v0.4.3.9 fix (2026-08-19):
--   * Captured recipes were being wiped on every login. CaptureCurrent
--     rewrites the whole SanctumDB.characters[key] record and, unlike
--     bank/mail/instances (which have explicit `existing.X` preservation
--     lines), `professions = CaptureProfessions()` was returning fresh
--     entries carrying only name/rank/maxRank -- dropping any per-
--     profession `recipes` sub-field that had been captured previously.
--     Operator's repro:
--       login Dreinar -> open Alchemy window -> recipes captured OK
--       logout, login Trishia -> Dreinar's Alchemy still there (only the
--         logging-in char's record is touched)
--       logout, login Dreinar -> Dreinar's Alchemy recipes GONE
--     Fix: CaptureProfessions now takes the character's previous
--     professions list as an argument and preserves the `recipes`
--     sub-field per profession name. name/rank/maxRank are still
--     live-scanned every capture (correct -- they're snapshots of the
--     skill line). This is exactly the WV-B-004 "additive only" pattern
--     bank/mail/instances already follow.
--     GENERAL RULE reinforced: any field that fills SLOWLY (via a
--     Blizzard-restricted event like tradeskill/bank/mail window open)
--     MUST be preserved across CaptureCurrent rebuilds. The default
--     assumption for capture code should be "preserve unless proven
--     live-scannable" -- the opposite of what this defect had.
--
-- v0.4.3.8 refinement (2026-08-19):
--   * Reagents tab: profession chip row now shows a chip for EVERY
--     recipe-bearing profession any toon has, whether recipes have been
--     captured for it yet or not. Was previously "professions with at
--     least one captured recipe" -- which silently hid professions the
--     operator has on some toon but never opened the tradeskill window
--     for. Operator's Shaman had Alchemy skilled up but no Alchemy chip
--     showed because no Alchemy recipes had ever been captured on any
--     toon.
--     Now: if the selected profession has zero captured recipes across
--     the whole roster, the detail panel shows an actionable empty state
--     -- "No recipes captured yet for Alchemy. Open the profession window
--     on: Zylaria, Trishya" -- with class-colored toon names, so the
--     operator knows exactly which characters to log in on to capture.
--     Gathering professions (Fishing, Herbalism, Mining, Skinning) still
--     excluded via NO_RECIPE_PROFESSIONS -- they have no recipe list.
--     No file-scope locals added (respects the WV-D-046 200-local budget).
--
-- v0.4.3.7 fix (2026-08-19):
--   * v0.4.3.6 introduced four new module-scope locals for the reagent grid
--     (REAG_NAME_COL_W, REAG_NEED_COL_W, REAG_TOON_CELL_W, REAG_ROW_H).
--     Sanctum's main chunk was already sitting close to Lua 5.1's HARD
--     limit of 200 local variables per function (the whole file executes
--     as one "main function" when loaded), so those four locals pushed
--     the count over and the addon failed to load with:
--       "main function has more than 200 local variables"
--     Fix: moved the four constants INSIDE RenderReagents (their only
--     caller). Main-chunk local count drops back below 200.
--     RULE for future work in this file: **any local that isn't shared
--     across functions belongs inside the function that uses it**, not at
--     module scope. Sanctum is now large enough that this matters --
--     future modules-in-one-file additions must either (a) declare their
--     locals inside a function, or (b) pack multiple constants into one
--     module-scope table (`local CFG = { A=1, B=2, ... }` costs 1 local
--     regardless of field count).
--
-- v0.4.3.6 refinements (2026-08-19):
--   * Upgrades ilvl filter loosened from +0 back to +2. Operator accepted
--     the trade-off point from v0.4.3.5's comment -- +0 filters out
--     legitimate quest rewards / dungeon greens where ilvl runs 2-5 above
--     minLevel. +2 keeps the Trinity/Zylaria offenders blocked (Silk Mantle
--     of Gamn ilvl 28 vs 21+2=23; Zylaria ilvl-23 Back cloaks vs 19+2=21)
--     without hiding the near-in-range legit upgrades. Fourth adjustment
--     of this constant this session: +10 -> +5 -> +0 -> +2.
--   * Reagents tab: per-toon reagent-count row rendered as a grid rather
--     than a wrapping single-line FontString. Previously "Copper Bar
--     need 6  Asuka 0  Asunah 0  ..." wrapped at word boundaries when the
--     roster exceeded ~6-7 toons; per-toon entries didn't line up across
--     reagents (Copper Bar's "Asuka" cell could sit under Tin Bar's
--     "Asunah" cell depending on name lengths). Grid layout:
--       Col 1 (132 px): reagent name
--       Col 2 ( 60 px): "need N"
--       Col 3+ ( 88 px each): per-toon "Name count" cells, wrapping to a
--         new grid row when the roster is wider than the panel; wrap rows
--         start at Col 3 (Col 1 and Col 2 stay empty on wrap lines) so the
--         reagent name doesn't repeat.
--     Trailing "(total N)" is placed as one more grid cell after the last
--     per-toon cell; wraps to a new grid row if the current one is already
--     full. Middle-dot separator (WV-D-031) dropped -- cell borders make
--     the separator unnecessary. Per-reagent block spacing +4 px for
--     readability. Existing per-reagent shortfall tracking (used by
--     Can-craft-now / Cannot-craft summaries) unchanged -- only the visual
--     layer changed.
--
-- v0.4.3.5 refinement (2026-08-18):
--   * Upgrades ilvl filter tightened to exact match: skip candidates whose
--     ilvl > target.level (was + 5 in v0.4.3.4, + 10 before that). Operator
--     observed Zylaria (Warlock, lvl 19) still seeing ilvl-21..23 items and
--     Trinity (lvl 21) still seeing ilvl-22..23 items. Explicit operator
--     rule: "ilvl must not exceed character level."
--     Trade-off documented at call site: in Vanilla, many legitimate quest
--     rewards and dungeon greens have ilvl > minLevel by a few points, so
--     items the character CAN wear right now will be filtered out. Operator
--     prefers this false-negative over the false-positive of showing gear
--     they consider "not for their level yet." If a real upgrade gets
--     over-filtered we can loosen back to +1 or +2.
--
-- v0.4.3.4 refinements (2026-08-18):
--   * Scrollbar positioning: Crafting, Cooldowns, Upgrades and Settings tabs
--     had their vertical slider sitting 4 px OUTSIDE the content frame's
--     right edge -- the scroll frame was anchored BOTTOMRIGHT (0, 0), so
--     the slider (which anchors GAP px right of scroll.TOPRIGHT/BOTTOMRIGHT)
--     ended up 4 px past the frame. Bags/Reagents were already using the
--     `-SCROLL_RESERVE, 0` inset from WV-D-024; extended the same pattern
--     to the four remaining scrollable tabs. Slider now sits ~2 px inside
--     the frame edge on every tab.
--   * Upgrades tab: added a visible horizontal slider under the chip row.
--     v0.4.3.3 shipped mouse-wheel-only horizontal scroll; operator couldn't
--     tell there was hidden content to scroll to. New upChipsSlider uses the
--     same 12 px thickness + Sanctum-blue thumb as the vertical sliders,
--     positioned in the ~6 px gap below the chip row. Auto-hides when all
--     chips fit in the viewport (small rosters). Detail-panel TOPLEFT y
--     bumped -80 -> -94 to leave room for the slider + a small gap.
--   * Upgrades filter: ilvl safety net tightened from +10 to +5. For
--     Trinity (Priest, lvl 21) an ilvl-28 Shoulder was surfacing along with
--     ilvl 22..27 Back cloaks -- items whose GetItemInfo minLevel passed the
--     level check but whose actual usability was doubtful. +5 keeps the
--     Kodobone-Necklace (ilvl 41 for lvl 21) case safely blocked while
--     rejecting these smaller anomalies. Trade-off documented at the call
--     site: reasonable low-level ilvl variance still passes (e.g. green
--     ilvl-24 for a lvl-20 target).
--
-- v0.4.3.3 refinement (2026-08-18):
--   * Upgrades tab: character chip row wrapped in a horizontal ScrollFrame.
--     Was clipping chips off the right edge of the frame when the roster
--     grew past ~7 characters (operator has 10+ toons, "Lumina" and later
--     chips ran off the visible area). Mouse-wheel over the chip row
--     scrolls horizontally through hidden chips. Scroll child sized to
--     fit the full chip row each render.
--
-- v0.4.3.2 fix (2026-08-18):
--   * v0.4.3.1 tightened the minLevel filter but items like Kodobone
--     Necklace (ilvl 41) still surfaced as candidates for Trinity (lvl 21)
--     -- GetItemInfo returns minLevel=0 for some Vanilla items that DO
--     have equip restrictions (Blizzard enforces via flags addons can't
--     read). Lua trap: `not 0` is false, so minLevel==0 slipped past
--     `not minLevel then return`, and `0 > 21` slipped past the level
--     filter. Ilvl-vs-target-level safety net added: skip if
--     ilvl > target.level + 10. Vanilla gear doesn't scale that far
--     above character level for legitimate low-minLevel equippables --
--     a threshold of +10 is safe and catches the anomalous cases.
--
-- v0.4.3.1 fix (2026-08-18):
--   * Upgrades scan was showing items the target character couldn't equip
--     because it treated missing minLevel as "no level requirement" instead
--     of "unknown -- can't verify." Old captures (bags/bank/mail from
--     before v0.4.3) didn't store minLevel; the GetItemInfo backfill only
--     ran when equipLoc or ilvl were missing, so items with those two
--     stored but no minLevel slipped past the filter. Operator Trinity
--     (Priest, lvl 21) saw ilvl-41 neck pieces from Asunah's bank as
--     candidates -- they should have been filtered out.
--     Fix: always run the GetItemInfo backfill, and skip items whose
--     minLevel is still nil after that (conservative -- better to omit a
--     legit upgrade than to show an unequippable one).
--
-- v0.4.3 feature (2026-08-18): Upgrades tab -- account-wide gear scan.
--   * New 6th tab "Upgrades" between Cooldowns and Settings.
--   * Layout: character chip row at the top; scrollable detail panel below
--     with the selected target's summary line and per-slot lists of
--     upgrade candidates (ALL matching items per slot, not just top-1
--     per operator request).
--   * Scan walks bag + bank + mail across every character, filtering by
--     equipLoc slot match, minLevel <= target.level, class-armor-allowed
--     subType (for armor slots), and ilvl > currently-equipped ilvl.
--     Weapon proficiency intentionally NOT filtered in v1 -- the game
--     colors unusable weapons in red already, and adding full class-weapon
--     rules would double the code size for marginal value.
--   * Rings and trinkets treated as two slots each; an INVTYPE_FINGER
--     candidate appears under both Ring 1 and Ring 2 (operator picks
--     which to replace based on ilvl of each equipped ring).
--   * Data model additions per character (additive per WV-B-004):
--       equipped = { [slotID] = { itemID, ilvl, minLevel, quality,
--                                 name, link, equipLoc, type, subType } }
--     Slot IDs: 1..3, 5..17 (skips 4 shirt + 19 tabard as cosmetic).
--     Captured via CaptureEquipped on PLAYER_LOGIN + every
--     PLAYER_EQUIPMENT_CHANGED (folded into CaptureCurrent).
--   * Item captures (bags/bank/mail) now also carry ilvl + minLevel from
--     GetItemInfo so cross-character scans have the fields locally. Old
--     captures fall back to GetItemInfo at scan time.
--   * Class-armor rules: Warrior/Paladin all types incl Plate + Shields;
--     Hunter/Shaman all up through Mail (Shaman + Shields); Rogue/Druid
--     Cloth+Leather; Priest/Mage/Warlock Cloth only. Simplified vs
--     Vanilla's level-40 plate/mail proficiency gates -- a Warrior below
--     40 can equip a plate item in Sanctum's view (Blizzard's UI also
--     lets you carry it, just not efficiently). Acceptable v1 shortcut.
--   * New event trigger: PLAYER_EQUIPMENT_CHANGED (re-captures equipped).
--   * Selection persisted to SanctumDB.ui.upgrades = { characterKey }.
--
-- v0.4.2.1 fix (2026-08-18):
--   * Roster slot column overflowed when a toon had a 2-digit mail count
--     (operator's Asukä hit 77 mail attachments; the "38 / 30 / 77" text
--     wrapped to two lines because the 70 px column only held ~"38 / 30 /").
--     Widened slots 70 -> 85 and trimmed gold 115 -> 100 to compensate --
--     "11g 22s 89c" (longest observed gold) still fits. Row width unchanged
--     so the RIGHT-anchored age column keeps its ~56 px clearance.
--
-- v0.4.2 feature (2026-08-18): mail support.
--   * Mailbox content now captured per-character alongside bags + bank on
--     MAIL_SHOW + every MAIL_INBOX_UPDATE while open. MAIL_CLOSED no-op
--     (mail APIs tear down as the frame closes, same as bank).
--   * Data model addition per character (additive per WV-B-004):
--       mail = { { sender, subject, money, daysLeft, wasRead,
--                  attachments = { { itemID, name, count, link, quality,
--                                    type, subType, equipLoc }, ... } }, ... }
--       mailUpdatedAt = timestamp of last mail capture
--     Vanilla exposes the first 50 mail messages; each carries up to 12
--     attachments (ATTACHMENTS_MAX_SEND). Money-only mail (AH deposits,
--     player-to-player coin transfers) shows in the message count but
--     contributes 0 to the item count.
--   * Bags tab: new "Mail -- N items in M messages" section below the
--     Bank section, same divider + label + icon-grid pattern. Cell pool
--     shared with bag+bank at higher indices.
--   * Character header shows the three-way split: "Zylaria -- 32 bag /
--     88 bank / 5 mail" when at least one of bank/mail captured; drops
--     to "32 bag (bank + mail not captured)" when only bags known.
--   * Roster slot column: "43 / 30 / 5" (bag / bank / mail) when EITHER
--     bank or mail is captured; zeros stand in for the uncaptured/empty
--     side. Falls back to "43 bag" only when neither has been captured.
--     Column widened 55 -> 70 px; gold column trimmed 130 -> 115 px to
--     accommodate (both changes cancel out row-width-wise, so age still
--     has its ~56 px clearance from WV-D-025).
--   * Mail items sort naturally by inbox order (oldest first, per Vanilla)
--     so items about to expire tend to appear at the top of the grid --
--     mail lasts 30 days in Vanilla; a 25-day-old mail is a soft warning
--     that the operator should collect it before it disappears.
--   * WarmItemCache also iterates mail attachments so cross-character
--     mail views resolve item descriptors.
--   * New event triggers: MAIL_SHOW, MAIL_INBOX_UPDATE, MAIL_CLOSED.
--
-- v0.4.1.1 fix (2026-08-18):
--   * BuildSortedItems hardcoded `for bagID = 0, 4 do` -- it skipped every
--     bank bag ID (-1, 5..11), so bank content flowed into SlotCount fine
--     (which uses pairs) but rendered as empty in the Bags-tab bank grid.
--     Operator observed roster showing "38 / 4" (correct) while the bag
--     view header said "Dreinar -- 38 bag / 0 bank" (wrong) and the bank
--     grid was empty. Fix: iterate the passed structure's bags via pairs,
--     not a hardcoded 0..4 range.
--
-- v0.4.1 feature (2026-08-18): bank support.
--   * Bank content is now captured per-character alongside bags. Bags tab
--     shows a "Bank -- N items" section below the bag grid on selected
--     characters, separated by a thin divider. Bag/bank split shown in
--     the character header ("Zylaria -- 32 bag / 88 bank"), and in the
--     roster's slot column ("32 / 88" when captured, "32 bag" when not).
--   * Bank data is only readable while the bank window is open in the
--     client (Blizzard restriction), so capture requires visiting a
--     banker on each character once. Same operational shape as recipes.
--     Captures fire on BANKFRAME_OPENED + every PLAYERBANKSLOTS_CHANGED
--     while open. BANKFRAME_CLOSED is a no-op (bank APIs tear down as the
--     frame closes and would return empty).
--   * Data model addition per character (additive per WV-B-004):
--       bank          = { [-1]=[items], [5]=[items], ..., [11]=[items] }
--       bankUpdatedAt = timestamp of last bank capture (for future
--                       staleness display)
--     Bank bag IDs in Vanilla: -1 is the main 28-slot bank pane; 5..11 are
--     the seven bag-in-bank slots.
--   * BuildSortedItems reused unchanged -- bank items follow the same
--     WV-D-014 priority sort as bags. Cell pool shared: bank cells sit at
--     pool indices past the bag cells.
--   * New event triggers: BANKFRAME_OPENED, BANKFRAME_CLOSED,
--     PLAYERBANKSLOTS_CHANGED.
--   * Groundwork for v0.4.2 upgrade query -- storing bank content means
--     the upgrade scan will see items in bank toons' storage, not just
--     what's currently in bags.
--
-- v0.4.0 feature (2026-08-18): Cooldowns tab -- instance lockouts + rested XP.
--   * New 5th tab "Cooldowns" between Reagents and Settings.
--   * Per-character block: name (class-colored) + level on the left, rested
--     XP on the right ("100% rested (1.0 lvl)" -- green when >= 100%, grey
--     otherwise; "max lvl" for level 60; "none" when no rested banked).
--   * Below each header: indented list of active raid/dungeon lockouts with
--     reset countdown ("2d 3h", "18h", "45m") and boss progress ("3/10
--     bosses"). Raid names in a subtle amber; dungeons in white.
--   * Characters with no active lockouts show "(no active instance lockouts)".
--   * Data model additions per character (all additive per WV-B-004):
--       restedXP  -- from GetXPExhaustion() at capture time
--       maxXP     -- from UnitXPMax("player") -- 0 at level cap
--       instances = { { name, resetAt, defeatedBosses, maxBosses, isRaid }, ... }
--     resetAt is an absolute timestamp so future sessions can compute the
--     countdown; expired entries (resetAt <= time()) are filtered at render.
--   * Capture:
--       - Rested XP folds into CaptureCurrent + the CollectDisplay live
--         overlay so the current character's rested is real-time.
--       - Instances captured via CaptureInstances on UPDATE_INSTANCE_INFO
--         (fires after RequestRaidInfo()). Kicked on PLAYER_LOGIN and each
--         time the operator opens the Cooldowns tab so kills-since-login
--         show up without a /reload.
--   * New event triggers: UPDATE_INSTANCE_INFO (raid lockout capture) and
--     PLAYER_UPDATE_RESTING (rested state changes when entering/leaving inn).
--
-- v0.3.3 feature (2026-08-18): Settings tab expansion.
--   * Four new persistent settings, all live-applied (no /reload needed):
--     - Items log entries retained (SanctumItemsLog cap): 10/20/50/100.
--       Was a fixed local ITEMS_LOG_CAP = 20; now GetItemsLogCap() reads
--       from SanctumDB.ui.itemsLogCap. Trims the log immediately on change.
--     - Bag grid cell size: Small (28) / Medium (34, default) / Large (40).
--       RenderBags now reads GetCellSize() and resizes every visible cell
--       + adjusts row/col spacing math on the next render.
--     - Location column show/hide in the Bags-tab roster. Hidden collapses
--       loc width to ~0 px; level/gold/slots/age slide left to fill the
--       reclaimed ~215 px. Row width unchanged so age still fits.
--     - Reset all data button. StaticPopup confirmation, then wipe of
--       SanctumDB.characters + SanctumItemsLog + SanctumDB.ui.reagents,
--       ApplyDefaults, re-capture current character, re-render every tab.
--   * Settings tab wrapped in a scroll region (MakeScrollArea helper)
--     because the four groups + title + reset button overflow the tab
--     height. Same 12 px custom slider as the other scrollable tabs.
--   * Extracted BuildRadioGroup helper -- roster sort, log cap, cell size,
--     and location-column groups all share the same shape (title label +
--     radio-button rows anchored TOPLEFT + accumulated y-offset).
--     ApplyRosterSortUI renamed conceptually to a settings-wide refresh
--     (keeps its historical name so ADDON_LOADED dispatch doesn't change).
--   * Additive per WV-B-004: existing SavedVariables entries without the
--     new fields get defaults on first load; older Sanctum installs upgrade
--     cleanly.
--
-- v0.3.2.4 refinement (2026-08-18):
--   * Reagents tab: per-reagent per-toon entries now separated by a dimmed
--     middle dot ("Dreinar 0  |*  Krishya 0  |*  Sheila 20") so each toon
--     reads as its own chunk. Was two spaces between entries -- readable
--     but at 9 characters the eye lost track of where one entry ended and
--     the next began. Middle dot (U+00B7) is Latin-1, already used
--     without issue in the Can-craft summary lines.
--   * The "no raw non-ASCII glyphs" rule from WV-D-030 stands for
--     characters WoW's default font might lack (✓ ★ → ← etc.); Latin-1
--     characters like · that Sanctum has been observed rendering are safe.
--
-- v0.3.2.3 fix (2026-08-18):
--   * Reagents tab: replaced the "has enough" checkmark (Unicode U+2713 ✓,
--     which the WoW default font FRIZQT does not include -- rendered as
--     a missing-glyph tofu square) with an inline color change: the
--     reagent count itself turns green when the toon has enough of it,
--     grey otherwise. No extra glyph, no font dependency.
--
-- v0.3.2.2 feature (2026-08-18): reagent cross-check tab.
--   * New tab "Reagents" (4th slot, between Crafting and Settings).
--     Answers "which of my toons has the mats to craft this?" -- second
--     half of WV-D-020's v0.3.2 slice.
--   * Layout: profession chips row -> recipe scroll list ->
--     detail panel with reagent-by-reagent per-toon inventory counts.
--     Detail panel also shows "Known by: <toons with difficulty>" and
--     a "Can craft NOW: <toons>" / "Cannot craft: <toons> (short N X)"
--     summary. A toon that has all mats but doesn't know the recipe is
--     surfaced in the "Can craft now" list with an explanatory suffix
--     -- useful for deciding who to mail reagents to.
--   * Data model addition per recipe: reagents = { { name, itemID,
--     count, itemLink }, ... }. Captured from GetTradeSkillNumReagents +
--     GetTradeSkillReagentInfo + GetTradeSkillReagentItemLink (and the
--     CRAFT_* variants). Additive per WV-B-004.
--   * Selection persisted to SanctumDB.ui.reagents = { profession, recipe }
--     so tab-switching / /reload doesn't lose your place.
--   * Inventory data comes from SanctumDB.characters[key].bags -- already
--     captured for the Bags tab, no new pipeline. Counts are as-of-last-login
--     for other toons; live for the current one via the CollectDisplay overlay.
--
-- v0.3.2.1 refinement (2026-08-18):
--   * Each profession block now shows a two-tier layout: the toon-summary
--     rows from v0.3.1.4 (Name / Level / Rank / RecipeCount, sorted by
--     rank desc) reappear ABOVE the recipe list from v0.3.2. Operator
--     wanted both: "who has this profession at what skill" plus the
--     deduped recipe list underneath.
--   * Per-toon recipe count in the summary rows is now the count for
--     that specific toon (49 for Trishia, 49 for Valkyria) rather than
--     the account unique-count in the header.
--   * Pool split: craftingRowPool became craftingToonRowPool +
--     craftingRecipeRowPool so both row types can be pooled independently.
--
-- v0.3.2 feature (2026-08-18): recipe-centric Crafting tab.
--   * Crafting layout redone: was per-toon rows showing recipe COUNTS;
--     now per-recipe rows showing the unified list across all toons who
--     know each recipe, with per-toon difficulty color-coded (grey /
--     green / yellow / orange / red per Blizzard's tradeskill convention).
--   * Each recipe row shows: recipe name (white), required character
--     level (grey "lvl N" or "lvl --" for spells / non-item recipes),
--     class-colored toon names each followed by "(difficulty)" in the
--     difficulty color.
--   * Profession header now doubles as a summary: "Blacksmithing  (24
--     unique recipes across 2 toons)" -- or "(no recipes captured yet --
--     open profession window on each toon)" when nothing has been captured.
--   * Recipes deduped by name across the account; sorted alphabetically
--     within each profession. Known-toons list per recipe wraps to
--     multiple lines when many toons know a recipe (row height computed
--     via GetStringHeight so it doesn't overlap the next recipe).
--   * Data model: recipes now carry `itemLink` (from GetTradeSkillItemLink
--     / GetCraftItemLink) and `requiredLevel` (from GetItemInfo). Additive
--     per WV-B-004; existing captures without the fields render as `lvl --`.
--   * "Level needed to CRAFT" is expressed via per-toon difficulty rather
--     than an absolute skill number -- the tradeskill API only reports
--     difficulty relative to the querying character's current skill, so
--     an absolute craft-skill threshold isn't directly available. The
--     per-toon color already conveys the operator's actual question:
--     "which of my toons is best at crafting this?"
--
-- v0.3.1.4 feature (2026-08-18):
--   * Bags-tab roster now shows a "Total" row at the bottom summing gold
--     across all characters. Displayed in warm amber (255/204/51) which
--     isn't any WoW class color so it can't be confused with a character.
--     Gold column aligned with the character gold column above; a thin
--     amber separator line sits above the row. Hidden when the roster is
--     empty. Counted into the roster scroll-content height so the slider
--     range accommodates the extra row.
--
-- v0.3.1.3 fix (2026-08-18):
--   * Bags-tab roster: age column ("3m ago", "1h ago") was overlapping the
--     slots column ("33 items", "43 items") because v0.3.1.2 narrowed the
--     row by 18 px (SCROLL_RESERVE) but left the fixed column widths as-is,
--     collapsing the space available to the RIGHT-anchored age column.
--     Loc trimmed 240 -> 210 and slots trimmed 70 -> 55 to reclaim the
--     needed room. Longest location "Trade District / Stormwind City" still
--     fits comfortably; longest slots "43 items" fits in 55 px.
--
-- v0.3.1.2 refinements (2026-08-18):
--   * Crafting toon rows redone as column-aligned Frames (Name / Level /
--     Rank / Recipes) mirroring the Bags-tab roster row layout. Was a
--     single space-separated FontString per row; visually cleaner and
--     scans column-by-column now. Profession headers unchanged.
--   * Bags-tab roster is scrollable. With 9 characters the roster was at
--     the LIST_H=180 ceiling; one more character would have clipped.
--   * Bags-tab item grid is scrollable too. Not strictly needed today
--     (43 items is the current max) but pre-wired so banks-with-many-items
--     work without re-layout when that phase lands.
--   * Extracted MakeScrollArea + UpdateScrollSlider helpers. Crafting,
--     roster, and bag grid all share the same wiring: 12 px slider (dark
--     background, Sanctum-blue thumb), mouse-wheel over the scroll area,
--     slider auto-hides when content fits.
--
-- v0.3.1.1 refinement (2026-08-18):
--   * Crafting tab is now scrollable. With the current roster the profession
--     list overflows the 480 px frame -- previously it just clipped past the
--     bottom edge. Header + hint stay pinned; everything below scrolls in a
--     ScrollFrame with a thin custom slider on the right and mouse-wheel
--     support over the scroll area. Slider hides when content fits.
--   * Line pool now allocated to the scroll child rather than the tab
--     container; no behavior change beyond parenting.
--   * Bags and Settings tabs unchanged (both fit within the frame).
--
-- v0.3.1 feature (2026-08-18): recipe capture layer.
--   * New capture surface: recipes per profession per character. Captured on
--     TRADE_SKILL_SHOW / TRADE_SKILL_UPDATE (Alchemy, Blacksmithing, Cooking,
--     Engineering, First Aid, Leatherworking, Poisons, Tailoring) and on
--     CRAFT_SHOW / CRAFT_UPDATE (Enchanting, Beast Training -- Vanilla's
--     separate Craft API). Data is only readable while the corresponding
--     window is open in the client (Blizzard restriction), so first-time
--     capture requires the operator to open each profession window once
--     per character. The stored list survives reloads / logouts.
--   * Data model addition per profession:
--       recipes = { { name, difficulty }, ... }
--     Additive per WV-B-004; existing SavedVariables entries stay valid.
--     difficulty is Vanilla's "trivial"/"easy"/"medium"/"optimal"/"difficult"
--     string; stored now for use by v0.3.1.x expandable per-recipe view.
--   * Filter list NO_RECIPE_PROFESSIONS = { Fishing, Herbalism, Mining,
--     Skinning } -- Fishing opens a trade skill window with just its own
--     ability listed (not a recipe worth counting); the gathering trio have
--     no window at all so capture never fires anyway.
--   * Crafting tab: each character row now shows " N recipes" (grey) after
--     the skill number when a count has been captured. Rows for gathering
--     professions, and rows for characters that haven't opened the window
--     yet, keep the plain "Name  lvl N  rank/max" form.
--   * Crafting tab hint updated to explain the "open the window once per
--     character" first-time-capture requirement.
--   * TRADE_SKILL_SHOW / _UPDATE and CRAFT_SHOW / _UPDATE trigger a
--     RenderCrafting() refresh iff the Crafting tab is currently active,
--     so counts update live while the window is being interacted with.
--
-- v0.3.0.1 refinement (2026-08-18):
--   * Crafting tab layout redone. Each profession is now its own header
--     line (Sanctum blue) with characters indented beneath, one per row.
--     Toons within a profession sort by highest proficiency first (rank
--     desc); ties break alphabetically. Each row shows character level
--     alongside skill:  "Zylaria  lvl 19  110/150".
--     Prior layout was a single compact line per profession using the
--     roster sort and no level -- fine at three characters, harder to
--     read as the roster grows.
--
-- v0.3.0 feature (2026-08-18):
--   * Tabbed UI framework: Bags | Crafting | Settings.
--     - Bags tab holds the existing roster + bag grid (unchanged content).
--     - Crafting tab (v0.3.0 minimal): compact profession list showing
--       which characters have each profession and their skill ranks.
--       Recipes come in v0.3.1.
--     - Settings tab (v0.3.0 minimal): roster sort selector with three
--       radio options (Name / Level desc / Last played desc). More
--       settings come in v0.3.3 (log entries retained, location column
--       show/hide, bag cell size, reset all data).
--   * Roster sort is now operator-configurable via the Settings tab and
--     persisted to SanctumDB.ui.rosterSort. Default: name.
--   * Active tab persists across sessions in SanctumDB.ui.activeTab.
--   * Frame height bumped from 440 to 480 to accommodate the tab bar
--     without shrinking content areas.
--
-- v0.2.1 change (2026-08-18):
--   * Roster sort simplified to name-alphabetical (case-insensitive).
--     Was faction -> class -> name; operator feedback with 5 characters
--     was that finding a specific character by scanning was awkward.
--     Alphabetical by name is easier to scan as the roster grows.
--     /sanctum professions uses the same order for consistency.
--
-- v0.2.0 feature (2026-08-18):
--   * Professions layer -- captures profession names + skill ranks per
--     character via GetNumSkillLines / GetSkillLineInfo. Whitelist of 14
--     known profession names (9 primary + 3 secondary + 2 class-specific).
--     English-only for v1; localized clients are a v2 concern.
--   * New event trigger: SKILL_LINES_CHANGED (fires when skills change).
--   * New slash command: /sanctum professions [name]
--       no arg      -> dumps all characters' professions
--       with name   -> dumps one character (substring match)
--   * Data model addition per character:
--       professions = { { name, rank, maxRank }, ... }
--     Additive; existing characters get empty list on load, populate on
--     next capture (WV-B-004 compliant).
--   * Recipes and reagents deferred to a future v2 (they require the
--     tradeskill window to be open, different event hooking).
--
-- v0.1.9 fixes (2026-08-18):
--   * Item descriptors (name/type/subType/equipLoc) now stored per-item
--     at capture time. Partially reverses WV-D-010's "display-time only"
--     rule: when the character being viewed isn't the current one, the
--     current session's GetItemInfo cache doesn't have the other char's
--     items -- so display-time lookup returns nil and sort collapses.
--     Store at capture time (when items ARE cached for the owner) and
--     the cross-character sort works durably.
--   * BuildSortedItems prefers stored descriptors, falls back to
--     GetItemInfo for entries captured before v0.1.9 (legacy heal).
--   * WarmItemCache on PLAYER_LOGIN iterates all stored items and
--     triggers GetItemInfo async loads so legacy uncached items resolve
--     within seconds without requiring a re-login of the owning char.
--   * Bag header name now uses the character's class color (was
--     hardcoded Sanctum blue). Matches the roster row above.
--
-- v0.1.8 fix (2026-08-18):
--   * The bag grid in the UI window was rendering items in bag-slot
--     order, not the WV-D-014 priority sort order. v0.1.6 put the sort
--     into AppendItemsLog (used by /sanctum items and the log) but did
--     not touch RenderBags (the grid renderer). Fix: extract the
--     flatten-and-sort logic into BuildSortedItems and use it in both.
--
-- v0.1.7 change (2026-08-18):
--   * Frame widened from 520 to 640 px; location column widened from 130
--     to 240 px so combined locations like "Lion's Pride Inn / Elwynn
--     Forest" fit on a single row without wrapping to two lines.
--     Other columns nudged slightly. Bag grid still fits comfortably
--     (12 cols x 34 px = 408 px < row area).
--
-- v0.1.6 change (2026-08-18):
--   * Item sort order changed per operator preference:
--       Weapon -> Armor -> Recipe -> Consumable -> Trade Goods ->
--       Quest -> Miscellaneous -> (any other type, alphabetical)
--     Was fully alphabetical by type; the new order groups equippables
--     first, then usables/craftables, then quest/junk. Within each type
--     the sub-sort (subType -> slot -> name) is unchanged. Sub-sort of
--     Armor by armor class (Cloth/Leather/Mail/Plate) is a future
--     refinement, TBD when bank inventory adds cross-armor comparisons.
--
-- v0.1.5 fixes (2026-08-18):
--   * GetParentZone: v0.1.4's logic returned "" when the current map was
--     already a Zone -- but on Classic Era 1.15.x, that's the answer we
--     want. Zone-text APIs return the innermost area name at inns
--     ("Lion's Pride Inn"), while the map system correctly returns the
--     containing zone ("Elwynn Forest"). Fix: return the current map's
--     name if it's a Zone (mapType 3) or Dungeon (mapType 4); walk up
--     only when we're at a Micro (mapType 5).
--   * PLAYER_LOGIN auto-log is now delayed 3 seconds via C_Timer.After
--     so the item cache has time to warm up. Without the delay, fresh
--     sessions produced entries like "[?] [itemID:NNN]" for items whose
--     info hadn't been downloaded from the server yet.
--
-- v0.1.4 additions (2026-08-18):
--   * parentZone captured via C_Map parent-walk; FormatLocation now
--     renders "Lion's Pride Inn / Elwynn Forest" at inns on 1.15.x where
--     GetSubZoneText returns empty (per Knowledge_Base.md §6.5 quirk)
--   * SanctumItemsLog now auto-appends on PLAYER_LOGIN and PLAYER_LOGOUT
--     (defensive) so the log always carries recent entries at session
--     boundaries -- no manual /sanctum items required to see current bags
--   * Items dump generation refactored into AppendItemsLog for reuse
--
-- (prior version comments below)
-- Sanctum v0.1.3 -- cross-character viewer for WoW Classic Era
--   * SavedVariables: SanctumDB (roster), SanctumItemsLog (items dump log)
--   * Captures on PLAYER_LOGIN, PLAYER_ENTERING_WORLD, BAG_UPDATE_DELAYED,
--     PLAYER_MONEY, PLAYER_LEVEL_UP, ZONE_CHANGED_NEW_AREA; PLAYER_LOGOUT
--     capture is defensive (skipped if reads look torn down)
--   * Captures zone + subZone per character
--   * Current character always shows live data; others show last snapshot
--   * Item descriptors (type / subType / equip slot) resolved at display
--     time via GetItemInfo -- not stored, keeps SavedVariables small
--   * Slash commands:
--       /sanctum, /sc          -- toggle window
--       /sanctum reset         -- re-center window
--       /sanctum where         -- dump raw location APIs for current char
--       /sanctum debug         -- dump stored roster to chat
--       /sanctum items [name]  -- dump items sorted by type; also appends
--                                 to SanctumItemsLog for offline review
--       /sanctum log [N]       -- print the last N item dumps from the log
--                                 (default 1); /sanctum log clear resets
--       /sanctum recapture     -- force a capture of the current character
--
-- v0.1.3 additions (2026-08-18):
--   * FormatLocation now renders as "subZone / zone" (operator preference)
--   * Zone capture now uses GetZoneText (was GetRealZoneText -- on 1.15.x
--     the "Real" variant appears to return the innermost area name at inns)
--   * /sanctum where -- diagnostic dumping all four location APIs raw
--   * EquipSlotText filters INVTYPE_NON_EQUIP* to empty (not "raw token")
--   * Item descriptor builder collapses duplicate type/subType (Vanilla
--     often reports Consumable/Consumable for basic potions and food)
--   * SanctumItemsLog SavedVariable + /sanctum log for offline review
--
-- v0.1.2 additions (2026-08-18):
--   * zone + subZone captured and shown in the UI row and in debug
--   * /sanctum items <name>  -- sorted item listing with descriptors
--   * Added ZONE_CHANGED_NEW_AREA to keep location fresh on zone changes
--
-- v0.1.1 fix: PLAYER_LOGOUT on Classic Era 1.15.x could fire with GetMoney()
--             returning 0 and C_Container returning empty bags, clobbering
--             the previous good snapshot. Now capture continuously during
--             play; skip logout capture if state reads look untrustworthy.

local ADDON_NAME = ...

-- v0.6.2 / WV-D-096: shared namespace table for helper functions that
-- would otherwise burn module-scope local slots. Lua 5.1 caps the main
-- chunk at 200 locals (WV-B-007 provenance) and Sanctum.lua sits close
-- enough that a single new `local function` has tipped over on four
-- separate PRs (WV-D-046 / WV-D-050 / WV-D-087 / WV-D-094).
--
-- Rule going forward: cheap helpers (formatters, one-off getters,
-- config-writer shims) live on `S.` rather than as `local function`s.
-- Big lifecycle functions (Capture*, Render*, MakeScrollArea, tab
-- machinery) stay as `local function` for now -- moving them touches
-- too many call sites for a single sweep PR. This first sweep converts
-- 10 low-call-site helpers; more can migrate as the pattern proves out.
local S = {}

-- v0.6.3 / WV-D-097: canonical helper for counting a specific itemID
-- across ONE character's bag + bank + mail. Mirrors the walker inside
-- CountReagentAcrossToons but scoped to a single toon (that helper
-- iterates the roster; this one iterates one character's storage).
-- Second helper added via the S. pattern after WV-D-096 -- earns
-- second-instance credit toward promoting the pattern to `WV-B-`.
--
-- The `d` argument is a character record shaped like CollectDisplay's
-- output (has .bags, .bank, .mail). Returns integer count (0 if none).
function S.CountItemOnCharacter(d, itemID)
    if not d or not itemID then return 0 end
    local total = 0
    if d.bags then
        for _, bag in pairs(d.bags) do
            for _, item in ipairs(bag) do
                if item.itemID == itemID then total = total + (item.count or 1) end
            end
        end
    end
    if d.bank then
        for _, bag in pairs(d.bank) do
            for _, item in ipairs(bag) do
                if item.itemID == itemID then total = total + (item.count or 1) end
            end
        end
    end
    if d.mail then
        for _, msg in ipairs(d.mail) do
            for _, a in ipairs(msg.attachments or {}) do
                if a.itemID == itemID then total = total + (a.count or 1) end
            end
        end
    end
    return total
end

-- v0.6.3 / WV-D-097: Chronoboon Displacer item IDs. Classic Era item
-- pair -- the empty Displacer snapshots your buffs into a Supercharged
-- one; the Supercharged one is what you use to re-apply the frozen
-- buffs before raid. For the Cooldowns tab's "which alt should I log
-- in as tonight?" question, the Supercharged variant is the load-
-- bearing signal (alts that HAVE a stored Chronoboon are raid-ready
-- in one click; alts that only have an empty Displacer need to
-- snapshot fresh buffs first).
--
-- IDs subject to operator in-game verification per WV-B-008 -- these
-- are transcribed from Wowhead memory; if the render shows nothing on
-- toons the operator KNOWS have a stored Chronoboon, the IDs are the
-- first thing to re-check.
S.CHRONOBOON_EMPTY_ITEM_ID       = 184937   -- Chronoboon Displacer
S.CHRONOBOON_SUPERCHARGED_ITEM_ID = 184938   -- Supercharged Chronoboon Displacer

-- v0.7.17 / WV-D-142: world buff spell IDs. Sanctum tracks these on the
-- current character via UNIT_AURA -> S.CaptureWorldBuffs, records each
-- to SanctumDB.characters[key].worldBuffs = { [spellID] = { name, icon,
-- expiresAt }, ... } where expiresAt is Unix-epoch absolute (survives
-- cross-session). Cooldowns tab renders every character's active buffs
-- above the instance-lockouts subsection.
--
-- IDs subject to operator in-game verification per WV-B-008: transcribed
-- from Wowhead memory. If a real buff isn't detected in-game, verify the
-- ID against the actual buff on the character's buff bar (mouseover ->
-- Wowhead link -> confirm ID). WoW Classic Era 1.15.x uses Vanilla-era
-- spell IDs; Retail's IDs may differ for the same-named buff.
S.WORLD_BUFF_IDS = {
    -- Onyxia/Nefarian head turn-ins (2h duration)
    [22888] = "Rallying Cry of the Dragonslayer",  -- Alliance capital turn-in
    [16609] = "Warchief's Blessing",               -- Horde capital turn-in
    -- Zul'Gurub Hakkar defeat (2h)
    [24425] = "Spirit of Zandalar",
    -- Felwood Cenarion moonwell (1h)
    [15366] = "Songflower Serenade",
    -- Dire Maul North tribute run (2h)
    [22817] = "Fengus' Ferocity",
    [22818] = "Mol'dar's Moxie",
    [22820] = "Slip'kik's Savvy",
    -- Sayge's Dark Fortune (Darkmoon Faire fortune teller, 2h)
    [23768] = "Sayge's Dark Fortune of Damage",
    [23736] = "Sayge's Dark Fortune of Agility",
    [23767] = "Sayge's Dark Fortune of Armor",
    [23766] = "Sayge's Dark Fortune of Intellect",
    [23737] = "Sayge's Dark Fortune of Stamina",
    [23738] = "Sayge's Dark Fortune of Spirit",
    [23735] = "Sayge's Dark Fortune of Strength",
    [23769] = "Sayge's Dark Fortune of Resistance",
}

-- WV-D-146: CurrentKey defined here (above S.CaptureWorldBuffs) rather
-- than at line ~1404 with the other Identity+capture helpers. In Lua 5.1,
-- a `local function` reference is resolved at compile time of the enclosing
-- chunk -- but the `local` binding it names is only in scope from its own
-- definition line onward. A call to CurrentKey from a function defined
-- ABOVE its declaration compiles as a GLOBAL lookup (nil), and the
-- `if not key then return end` guard fires silently. Same class of bug as
-- WV-D-119 (Reliquary POI store) and WV-D-131 (Reliquary drop wiring).
-- Keeping CurrentKey up here means every S.* function in the rest of the
-- file can call it without the forward-reference trap.
local function CurrentKey()
    local realm = GetRealmName() or "Unknown"
    local name  = UnitName("player") or "Unknown"
    return realm .. "." .. name
end

-- v0.7.17 / WV-D-142: capture the current character's active world buffs.
-- Called by the UNIT_AURA event handler (unit-filtered to "player") and
-- from PLAYER_LOGIN so a fresh session's initial snapshot is taken. The
-- returned table REPLACES the character's stored worldBuffs (rather than
-- merging) -- that way expired buffs drop off automatically without a
-- cleanup pass.
--
-- UnitBuff returns spellID as its 10th field on Classic Era 1.15.x
-- (WoWpedia signature: name, icon, count, dispelType, duration,
-- expirationTime, source, isStealable, nameplateShowPersonal, spellId,
-- ...). expirationTime is in GetTime() reference (seconds since client
-- start); we convert to Unix-epoch by adding (expirationTime - GetTime())
-- to time(). That way the cross-session display can compute remaining
-- as `expiresAt - time()` even after /reload.
function S.CaptureWorldBuffs()
    if not UnitBuff then return end                     -- WV-B-001
    local key = CurrentKey and CurrentKey()
    if not key then return end
    if not (SanctumDB and SanctumDB.characters) then return end
    SanctumDB.characters[key] = SanctumDB.characters[key] or {}
    local wb = {}
    local now = time()
    local gt  = GetTime and GetTime() or 0
    for i = 1, 40 do
        local name, icon, _, _, _, expirationTime, _, _, _, spellId = UnitBuff("player", i)
        if not name then break end
        local id = tonumber(spellId)
        if id and S.WORLD_BUFF_IDS[id] then
            local remaining = (expirationTime or 0) - gt
            if remaining > 0 then
                wb[id] = {
                    name      = name,
                    icon      = icon,
                    expiresAt = now + remaining,
                }
            end
        end
    end
    SanctumDB.characters[key].worldBuffs = wb
end

-- v0.6.5 / WV-D-105: soulbound detection for the Upgrades tab.
--
-- Problem: the Upgrades scan (WV-D-038 onward) lists candidate items
-- across every character's bag/bank/mail; but if an item on Character
-- A is already soulbound to A, Character B literally cannot equip it
-- (Vanilla binding is per-instance, not per-account). Those rows are
-- noise -- they promise upgrades that can't be traded.
--
-- Combined approach (bindType fast-path + tooltip scan for BoE only):
--   * bindType 1 (BoP)  -> ALWAYS bound to whoever picked it up -- if
--                          it's in Asukae's bag, it's stuck there.
--                          No tooltip scan needed; the item type alone
--                          answers the question.
--   * bindType 2 (BoE)  -> bound ONLY if equipped-then-removed; the
--                          per-instance state isn't in GetItemInfo,
--                          so we scan the item's live tooltip for
--                          the "Soulbound" indicator.
--   * bindType 0/3/4    -> not bound (unbound / account-bound / quest).
--
-- Scan MUST happen inline at capture time (CaptureBags / CaptureBank)
-- because `SetBagItem(bag, slot)` reads the live bag+slot -- there's
-- no way to scan a captured snapshot after the fact (the item may have
-- moved or the character logged out). Mail items are never bound in
-- Vanilla (you can't mail soulbound items), so CaptureMail skips the
-- check entirely and item.bound stays nil there.
--
-- Additive per WV-B-004: existing captures without the .bound field
-- get treated as "unknown -> include as candidate" (permissive default,
-- same behavior as pre-v0.6.5). Zero regression; the filter takes
-- effect on each character after their next bag / bank capture.
--
-- Hidden GameTooltip owned by WorldFrame with ANCHOR_NONE so it never
-- flashes on screen. Standard community pattern for tooltip scanning
-- on Classic Era (Blizzard's own AH addon uses the same trick).
if CreateFrame then
    S.scanTooltip = CreateFrame("GameTooltip", "SanctumScanTooltip", nil, "GameTooltipTemplate")
    if S.scanTooltip and S.scanTooltip.SetOwner and WorldFrame then
        S.scanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
    end
end

-- Walk the hidden tooltip's FontStrings for the "Soulbound" indicator.
-- Blizzard's game clients tag the bound line with ITEM_SOULBOUND (the
-- localized string constant, "Soulbound" on enUS). We match against
-- the constant when available, fall back to the literal string so a
-- freshly-loaded session before the constant resolves still works.
function S.IsItemBoundInSlot(bag, slot)
    if not S.scanTooltip or not S.scanTooltip.SetBagItem then return false end
    S.scanTooltip:ClearLines()
    -- SetBagItem may return the item's binding as its second return on
    -- some clients but we don't rely on it -- the tooltip lines are the
    -- source of truth. WV-B-002: guard the return.
    local ok = pcall(S.scanTooltip.SetBagItem, S.scanTooltip, bag, slot)
    if not ok then return false end
    local target1 = _G.ITEM_SOULBOUND or "Soulbound"
    local target2 = _G.ITEM_BIND_ON_PICKUP or "Binds when picked up"
    for i = 1, S.scanTooltip:NumLines() or 0 do
        local fs = _G["SanctumScanTooltipTextLeft" .. i]
        if fs then
            local text = fs:GetText()
            if text then
                if text == target1 or text:find(target1, 1, true) then return true end
            end
        end
    end
    return false
    -- Note: target2 (BoP text) is NOT used to decide bound -- a BoP
    -- item in a bag was picked up by this character (making it bound),
    -- but ITEM_BIND_ON_PICKUP alone in the tooltip only tells us the
    -- item's TYPE, not whether the specific instance is soulbound yet.
    -- The bindType-1 fast path in CaptureItemBinding handles BoP more
    -- reliably because it works on stored data too.
end

-- Return whether an item is bound (soulbound). Combines the bindType
-- fast-path (BoP always bound, no scan needed) with a tooltip scan
-- for BoE items only. Nil-safe on every API surface (WV-B-001).
function S.CaptureItemBinding(bag, slot, itemID)
    if not itemID then return false end
    local bindType
    if GetItemInfo then
        local _, _, _, _, _, _, _, _, _, _, _, _, _, bt = GetItemInfo(itemID)
        bindType = bt
    end
    if bindType == 1 then
        return true                     -- BoP: bound the moment picked up
    elseif bindType == 2 then
        return S.IsItemBoundInSlot(bag, slot)  -- BoE: only bound if equipped
    end
    return false                        -- unbound / account-bound / quest / unknown
end

-- v0.7.0 / WV-D-106: faction filter. Three-state radio in Settings
-- (first position). Modes: "all" | "Alliance" | "Horde". When set to a
-- specific faction, EVERY tab excludes characters of the other faction,
-- **including the current character if it doesn't match** -- per
-- operator's Q3: "if current character is alliance and i choose horde,
-- it should not be displayed. only horde characters and vice versa."
-- Strict filter, no current-char exemption. Applied everywhere Sanctum
-- iterates the roster: CollectDisplay (Bags / Cooldowns / Upgrades
-- chip picker), RenderCrafting's `byProfession` builder, Reagents'
-- `CollectRecipesForProfession` + `CountReagentAcrossToons`, and
-- Upgrades' `VisitAllStoredItems`.
--
-- Additive per WV-B-004: SanctumDB.ui.factionFilter defaults to "all"
-- on fresh installs and on existing installs missing the key.
function S.ShouldShowChar(ch)
    local mode = (SanctumDB and SanctumDB.ui and SanctumDB.ui.factionFilter) or "all"
    if mode == "all" then return true end
    return ch and ch.faction == mode
end

SanctumDB       = SanctumDB       or {}
SanctumItemsLog = SanctumItemsLog or {}

-- v0.3.3: retention cap for SanctumItemsLog is now operator-configurable
-- via the Settings tab. GetItemsLogCap reads the live value from
-- SanctumDB.ui.itemsLogCap with a fallback default so calls before
-- ApplyDefaults still work. Was a fixed local `ITEMS_LOG_CAP = 20`.
local function GetItemsLogCap()
    return (SanctumDB and SanctumDB.ui and SanctumDB.ui.itemsLogCap) or 20
end

-- Profession whitelist (v0.2.0). English names only; localized clients
-- (French "Cuisine", German "Kochkunst", etc.) are a v2 concern. Filters
-- out weapon skills, languages, class combat skills, riding, etc.
local PROFESSIONS = {
    -- Primary (9)
    ["Alchemy"]        = true,
    ["Blacksmithing"]  = true,
    ["Enchanting"]     = true,
    ["Engineering"]    = true,
    ["Herbalism"]      = true,
    ["Leatherworking"] = true,
    ["Mining"]         = true,
    ["Skinning"]       = true,
    ["Tailoring"]      = true,
    -- Secondary (3)
    ["Cooking"]        = true,
    ["First Aid"]      = true,
    ["Fishing"]        = true,
    -- Class-specific (2)
    ["Poisons"]        = true,  -- Rogue
    ["Beast Training"] = true,  -- Hunter
}

-- v0.3.1: professions that have no meaningful recipe list even though a
-- trade skill window may open for them. Fishing opens a trade skill window
-- with a single "Fishing" ability (not a recipe worth counting). Herbalism,
-- Mining and Skinning have no window at all, so they're naturally absent
-- from any capture -- listing them here is defensive documentation for
-- future readers, not a filter that needs to fire.
local NO_RECIPE_PROFESSIONS = {
    ["Fishing"]   = true,
    ["Herbalism"] = true,
    ["Mining"]    = true,
    ["Skinning"]  = true,
}

-- Item type sort priority (v0.1.6, operator preference). Lower = earlier
-- in the sort. Types not listed fall to the end and sort alphabetically
-- among themselves.
local TYPE_ORDER = {
    ["Weapon"]        = 1,
    ["Armor"]         = 2,
    ["Recipe"]        = 3,
    ["Consumable"]    = 4,
    ["Trade Goods"]   = 5,
    ["Quest"]         = 6,
    ["Miscellaneous"] = 7,
}
local TYPE_ORDER_DEFAULT = 99

-- v0.6.2 / WV-D-096: moved to S. -- see namespace note near ADDON_NAME.
function S.TypeOrder(t)
    return TYPE_ORDER[t] or TYPE_ORDER_DEFAULT
end

-- ---------------------------------------------------------------------------
-- Defaults + constants
-- ---------------------------------------------------------------------------

local function ApplyDefaults()
    SanctumDB.characters = SanctumDB.characters or {}
    SanctumDB.ui         = SanctumDB.ui         or {}
    if SanctumDB.ui.point         == nil then SanctumDB.ui.point         = "CENTER" end
    if SanctumDB.ui.relativePoint == nil then SanctumDB.ui.relativePoint = "CENTER" end
    if SanctumDB.ui.x             == nil then SanctumDB.ui.x             = 0        end
    if SanctumDB.ui.y             == nil then SanctumDB.ui.y             = 0        end
    if SanctumDB.ui.rosterSort    == nil then SanctumDB.ui.rosterSort    = "name"   end  -- v0.3.0
    if SanctumDB.ui.activeTab     == nil then SanctumDB.ui.activeTab     = "bags"   end  -- v0.3.0
    if SanctumDB.ui.itemsLogCap        == nil then SanctumDB.ui.itemsLogCap        = 20   end  -- v0.3.3
    if SanctumDB.ui.showLocationColumn == nil then SanctumDB.ui.showLocationColumn = true end  -- v0.3.3
    if SanctumDB.ui.bagCellSize        == nil then SanctumDB.ui.bagCellSize        = 34   end  -- v0.3.3
    if SanctumDB.ui.factionFilter      == nil then SanctumDB.ui.factionFilter      = "all" end  -- v0.7.0 / WV-D-106
    if SanctumDB.ui.background         == nil then SanctumDB.ui.background         = "transparent" end  -- v0.7.6 / WV-D-115
    if SanctumDB.ui.welcomeShown       == nil then SanctumDB.ui.welcomeShown       = false end  -- v0.7.12 / WV-D-142: first-load welcome
end

local FRAME_W   = 640  -- v0.1.7: widened from 520 to fit combined-format locations
local FRAME_H   = 480  -- v0.3.0: bumped from 440 to add the tab bar without shrinking content
local ROW_H     = 20
local TAB_TOP   = -36  -- v0.3.0: tab bar sits where the roster used to start
local TAB_H     = 24
local TAB_W     = 100
local CONTENT_TOP = TAB_TOP - TAB_H - 6  -- content area starts below the tab bar
local LIST_H    = 180
local CELL      = 34          -- default bag-grid cell size; overridden by SanctumDB.ui.bagCellSize (v0.3.3)
local GRID_COLS = 12

-- v0.3.3: read live bag-cell size (operator-configurable via Settings tab).
local function GetCellSize()
    return (SanctumDB and SanctumDB.ui and SanctumDB.ui.bagCellSize) or CELL
end

-- Roster sort options (v0.3.0). Persisted to SanctumDB.ui.rosterSort.
local SORT_OPTIONS = {
    { id = "name",            label = "Name (A -> Z)" },
    { id = "level_desc",      label = "Level (highest first)" },
    { id = "lastplayed_desc", label = "Last played (most recent first)" },
}

-- Return the sort comparator matching SanctumDB.ui.rosterSort.
-- Comparator signature: fn(a, b) -> boolean where a and b are character
-- records with .name, .level, .updatedAt fields.
local function GetRosterSortFn()
    local mode = (SanctumDB and SanctumDB.ui and SanctumDB.ui.rosterSort) or "name"
    if mode == "level_desc" then
        return function(a, b)
            local al, bl = a.level or 0, b.level or 0
            if al ~= bl then return al > bl end
            return ((a.name or ""):lower()) < ((b.name or ""):lower())
        end
    elseif mode == "lastplayed_desc" then
        return function(a, b)
            local at, bt = a.updatedAt or 0, b.updatedAt or 0
            if at ~= bt then return at > bt end
            return ((a.name or ""):lower()) < ((b.name or ""):lower())
        end
    else  -- "name" default
        return function(a, b)
            return ((a.name or ""):lower()) < ((b.name or ""):lower())
        end
    end
end

-- ---------------------------------------------------------------------------
-- Client-compat guards (WV-B-001, WV-B-002)
-- ---------------------------------------------------------------------------

-- v0.2.0: capture the player's professions and skill ranks.
-- Uses the Vanilla GetNumSkillLines / GetSkillLineInfo API (Classic Era
-- 1.15.x still has these). Guarded per WV-B-001. Filters by the
-- PROFESSIONS whitelist so we skip weapon skills, languages, etc.
-- v0.4.3.9: takes an optional `existing` list (the character's previous
-- professions entries) so we can PRESERVE the per-profession `recipes`
-- sub-field across CaptureCurrent rebuilds. Without this, logging in as
-- a character with previously-captured recipes wiped them: CaptureCurrent
-- fully rewrites `SanctumDB.characters[key]`, and the fresh
-- CaptureProfessions() returns entries carrying only name/rank/maxRank.
-- Operator surfaced this: Alchemy recipes captured on Dreinar disappeared
-- after logging out and back in. `recipes` is captured slowly (requires
-- opening the tradeskill window) so throwing them away every login is a
-- WV-B-004 violation. name/rank/maxRank are live-scanned and correctly
-- overwritten each capture; only `recipes` needs preservation.
local function CaptureProfessions(existing)
    local previousRecipes = {}
    if existing then
        for _, p in ipairs(existing) do
            if p.name and p.recipes then
                previousRecipes[p.name] = p.recipes
            end
        end
    end
    local list = {}
    if not GetNumSkillLines or not GetSkillLineInfo then return list end
    local n = GetNumSkillLines() or 0
    for i = 1, n do
        local skillName, header, _, skillRank, _, _, skillMaxRank = GetSkillLineInfo(i)
        if skillName and not header and PROFESSIONS[skillName] then
            table.insert(list, {
                name    = skillName,
                rank    = skillRank    or 0,
                maxRank = skillMaxRank or 0,
                recipes = previousRecipes[skillName],  -- v0.4.3.9: preserve if any
            })
        end
    end
    -- Sort alphabetical for consistent display.
    table.sort(list, function(a, b) return (a.name or "") < (b.name or "") end)
    return list
end

-- v0.3.1: helper that stores a captured recipe list on the current
-- character's matching profession row. Additive per WV-B-004.
local function StoreRecipesOnProfession(profName, recipes)
    if not profName or not SanctumDB or not SanctumDB.characters then return end
    local realm  = GetRealmName() or "UnknownRealm"
    local name   = UnitName("player") or "Unknown"
    local key    = realm .. "." .. name
    local d      = SanctumDB.characters[key]
    if not (d and d.professions) then return end
    for _, p in ipairs(d.professions) do
        if p.name == profName then
            p.recipes = recipes
            return
        end
    end
end

-- v0.3.1: capture recipes from the currently-open trade skill window.
-- Trade skill data is only readable while the window is open (Blizzard
-- restriction to reduce packet spam), so this is called on TRADE_SKILL_SHOW
-- and TRADE_SKILL_UPDATE. Guarded per WV-B-001 / WV-B-002.
--
-- Skips category headers (the collapsible group labels in the tradeskill
-- list) and skips whitelisted no-recipe professions like Fishing.
--
-- v0.3.2 additions: also captures itemLink (from GetTradeSkillItemLink) and
-- the resulting item's required character level (from GetItemInfo). Both
-- are best-effort -- some recipes produce spells or reagents with no
-- itemLink or no minimum level, in which case the fields stay nil.
local function CaptureRecipes()
    if not GetTradeSkillLine or not GetNumTradeSkills or not GetTradeSkillInfo then
        return
    end
    local profName = GetTradeSkillLine()
    if not profName or profName == "UNKNOWN" then return end
    if NO_RECIPE_PROFESSIONS[profName] then return end
    if not PROFESSIONS[profName] then return end  -- unknown / localized name

    local recipes = {}
    local n = GetNumTradeSkills() or 0
    for i = 1, n do
        local skillName, difficulty = GetTradeSkillInfo(i)
        -- Category headers report type == "header" and are collapsible groups
        -- rather than actual craftable recipes. Skip them.
        if skillName and difficulty and difficulty ~= "header" then
            local entry = {
                name       = skillName,
                difficulty = difficulty,  -- "trivial"/"easy"/"medium"/"optimal"/"difficult"
            }
            -- v0.3.2: capture the resulting item's link + required character
            -- level. GetTradeSkillItemLink is available in Classic Era; guarded
            -- per WV-B-001. Some recipes produce non-item results (Alchemy
            -- transmutes producing spells, some Enchanting) -- link stays nil.
            if GetTradeSkillItemLink then
                local link = GetTradeSkillItemLink(i)
                if link then
                    entry.itemLink = link
                    if GetItemInfo then
                        local _, _, _, _, minLevel = GetItemInfo(link)
                        if minLevel and minLevel > 0 then
                            entry.requiredLevel = minLevel
                        end
                    end
                end
            end
            -- v0.3.2.2: capture reagents list. GetTradeSkillNumReagents and
            -- GetTradeSkillReagentInfo are Vanilla tradeskill APIs; guarded.
            -- itemID extracted from the reagent's itemLink so we can look
            -- reagents up by ID in other characters' bag inventories.
            if GetTradeSkillNumReagents and GetTradeSkillReagentInfo then
                local nr = GetTradeSkillNumReagents(i) or 0
                if nr > 0 then
                    entry.reagents = {}
                    for j = 1, nr do
                        local rname, _, rcount = GetTradeSkillReagentInfo(i, j)
                        local rlink = GetTradeSkillReagentItemLink and GetTradeSkillReagentItemLink(i, j)
                        local rid
                        if rlink then
                            -- itemLink format: "|cffXXXXXX|Hitem:ID:...|h[Name]|h|r"
                            rid = tonumber(rlink:match("item:(%d+)"))
                        end
                        table.insert(entry.reagents, {
                            name    = rname,
                            itemID  = rid,
                            count   = rcount or 0,
                            itemLink = rlink,
                        })
                    end
                end
            end
            table.insert(recipes, entry)
        end
    end
    StoreRecipesOnProfession(profName, recipes)
end

-- v0.6.0 / WV-D-094: per-recipe COOLDOWNS capture inlined at the
-- TRADE_SKILL_SHOW event handler (below), NOT declared as a
-- `local function CaptureCooldowns()` here.
--
-- WHY inline: Sanctum.lua sits exactly at Lua 5.1's 200-local ceiling
-- (WV-D-046 / WV-D-050 / WV-D-087). Declaring a new `local function`
-- at module scope for this capture pushed us over on the first parse
-- of this PR; symptom was `local ev = CreateFrame("Frame")` failing to
-- parse ~4000 lines away. Same trap this file has fallen into three
-- times before; the module-scope-local sweep parked under WV-D-090
-- is now overdue.
--
-- CAPTURE STRATEGY (observation-based, mirrors recipe capture):
--   * GetTradeSkillCooldown(idx) returns seconds-remaining while on
--     cooldown, nil when ready OR when the recipe has no cooldown
--     mechanism at all. Ambiguity on nil is resolved by build-up:
--   * If > 0, we KNOW the recipe has a cooldown -> store readyAt.
--   * If nil AND we've previously stored this recipe, we know its
--     mechanism exists -> mark readyAt = 0 (ready NOW).
--   * If nil AND never seen -> probably no-cooldown-recipe, skip
--     (avoids polluting the view with every recipe in the book).
--
-- STORAGE (additive per WV-B-004):
--   SanctumDB.characters[key].cooldowns = {
--     [recipeName] = { readyAt = <unix>, sourceProfession = "Alchemy" },
--     ...
--   }
--
-- WV-B-001 guards on every API surface. Silent no-op on absent APIs.

-- v0.3.1: capture crafts from the currently-open craft window. Vanilla's
-- Enchanting and Beast Training use this separate API rather than the
-- tradeskill one. Guarded per WV-B-001 / WV-B-002.
--
-- v0.3.2: Enchanting produces spells applied to items, not items themselves,
-- so GetCraftItemLink returns nil in most cases -- itemLink and
-- requiredLevel typically stay unset here. Attempted anyway for completeness.
local function CaptureCrafts()
    if not GetCraftName or not GetNumCrafts or not GetCraftInfo then return end
    local profName = GetCraftName()
    if not profName or profName == "UNKNOWN" then return end
    if NO_RECIPE_PROFESSIONS[profName] then return end
    if not PROFESSIONS[profName] then return end

    local recipes = {}
    local n = GetNumCrafts() or 0
    for i = 1, n do
        -- GetCraftInfo returns (name, subSpellName, type, numAvailable,
        -- isExpanded, trainingPointCost, requiredLevel). type == "header"
        -- marks a category header we skip.
        local craftName, _, ctype = GetCraftInfo(i)
        if craftName and ctype and ctype ~= "header" then
            local entry = {
                name       = craftName,
                difficulty = ctype,  -- "trivial"/"easy"/"medium"/"optimal"/"difficult"
            }
            if GetCraftItemLink then
                local link = GetCraftItemLink(i)
                if link then
                    entry.itemLink = link
                    if GetItemInfo then
                        local _, _, _, _, minLevel = GetItemInfo(link)
                        if minLevel and minLevel > 0 then
                            entry.requiredLevel = minLevel
                        end
                    end
                end
            end
            -- v0.3.2.2: reagent capture for the CRAFT API (Enchanting, Beast
            -- Training). Same shape as CaptureRecipes above.
            if GetCraftNumReagents and GetCraftReagentInfo then
                local nr = GetCraftNumReagents(i) or 0
                if nr > 0 then
                    entry.reagents = {}
                    for j = 1, nr do
                        local rname, _, rcount = GetCraftReagentInfo(i, j)
                        local rlink = GetCraftReagentItemLink and GetCraftReagentItemLink(i, j)
                        local rid
                        if rlink then
                            rid = tonumber(rlink:match("item:(%d+)"))
                        end
                        table.insert(entry.reagents, {
                            name    = rname,
                            itemID  = rid,
                            count   = rcount or 0,
                            itemLink = rlink,
                        })
                    end
                end
            end
            table.insert(recipes, entry)
        end
    end
    StoreRecipesOnProfession(profName, recipes)
end

local function GetSlotCount(bag)
    if C_Container and C_Container.GetContainerNumSlots then
        return C_Container.GetContainerNumSlots(bag) or 0
    elseif _G.GetContainerNumSlots then
        return _G.GetContainerNumSlots(bag) or 0
    end
    return 0
end

function S.GetSlotInfo(bag, slot)  -- v0.6.2 / WV-D-096 moved from module-scope local
    if C_Container and C_Container.GetContainerItemInfo then
        return C_Container.GetContainerItemInfo(bag, slot)  -- returns table or nil
    elseif _G.GetContainerItemInfo then
        local icon, count, _, quality, _, _, link, _, _, itemID = _G.GetContainerItemInfo(bag, slot)
        if not itemID then return nil end
        return { iconFileID = icon, stackCount = count, hyperlink = link, itemID = itemID, quality = quality }
    end
    return nil
end

-- ---------------------------------------------------------------------------
-- Identity + capture
-- ---------------------------------------------------------------------------
-- Note: CurrentKey() is defined earlier in this file (above
-- S.CaptureWorldBuffs) to avoid the Lua 5.1 forward-reference trap. See
-- WV-D-146.

local function CaptureBags()
    local bags = {}
    for bag = 0, 4 do
        local slots = GetSlotCount(bag)
        local list = {}
        if slots and slots > 0 then
            for slot = 1, slots do
                local info = S.GetSlotInfo(bag, slot)
                if info and info.itemID then
                    -- v0.1.9: enrich with GetItemInfo at capture time so
                    -- cross-character views can sort correctly. Nil-safe:
                    -- if GetItemInfo returns nil (uncached), store nil
                    -- and rely on the display-time fallback + cache warm.
                    -- v0.4.3: also capture ilvl + minLevel for the Upgrades scan.
                    -- v0.4.3.12: also capture quality (Upgrades row color).
                    -- v0.4.3.14: pass the itemLink (falling back to itemID)
                    -- so `itemName` includes any random suffix ("Conjurer's
                    -- Mantle of the Owl") rather than the collapsed base
                    -- name GetItemInfo(itemID) returns.
                    local itemName, itemType, itemSubType, itemEquipLoc, itemLevel, itemMinLevel, itemQuality
                    if GetItemInfo then
                        itemName, _, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, _, itemEquipLoc =
                            GetItemInfo(info.hyperlink or info.itemID)
                    end
                    table.insert(list, {
                        itemID   = info.itemID,
                        count    = info.stackCount or 1,
                        link     = info.hyperlink,
                        name     = itemName,
                        type     = itemType,
                        subType  = itemSubType,
                        equipLoc = itemEquipLoc,
                        ilvl     = itemLevel,     -- v0.4.3
                        minLevel = itemMinLevel,  -- v0.4.3
                        quality  = itemQuality or info.quality,  -- v0.4.3.12
                        bound    = S.CaptureItemBinding(bag, slot, info.itemID),  -- v0.6.5 / WV-D-105
                    })
                end
            end
        end
        bags[bag] = list
    end
    return bags
end

-- v0.4.1: bank bag IDs in Vanilla. -1 is the main bank pane (28 slots);
-- 5..11 are the seven auxiliary bank-bag slots you can attach bags into.
-- Content is only readable while the bank window is open (BANKFRAME_OPENED
-- through BANKFRAME_CLOSED), so CaptureBank is called from those events
-- rather than from the general capture path.
local BANK_BAG_IDS = { -1, 5, 6, 7, 8, 9, 10, 11 }

local function CaptureBank()
    local bank = {}
    for _, bag in ipairs(BANK_BAG_IDS) do
        local slots = GetSlotCount(bag)
        local list = {}
        if slots and slots > 0 then
            for slot = 1, slots do
                local info = S.GetSlotInfo(bag, slot)
                if info and info.itemID then
                    -- v0.4.3: also capture ilvl + minLevel for the Upgrades scan.
                    -- v0.4.3.12: also capture quality (Upgrades row color).
                    -- v0.4.3.14: pass link to GetItemInfo so random-suffix
                    -- names round-trip ("Conjurer's Mantle of the Owl"
                    -- rather than the collapsed "Conjurer's Mantle").
                    local itemName, itemType, itemSubType, itemEquipLoc, itemLevel, itemMinLevel, itemQuality
                    if GetItemInfo then
                        itemName, _, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, _, itemEquipLoc =
                            GetItemInfo(info.hyperlink or info.itemID)
                    end
                    table.insert(list, {
                        itemID   = info.itemID,
                        count    = info.stackCount or 1,
                        link     = info.hyperlink,
                        name     = itemName,
                        type     = itemType,
                        subType  = itemSubType,
                        equipLoc = itemEquipLoc,
                        ilvl     = itemLevel,     -- v0.4.3
                        minLevel = itemMinLevel,  -- v0.4.3
                        quality  = itemQuality or info.quality,  -- v0.4.3.12
                        bound    = S.CaptureItemBinding(bag, slot, info.itemID),  -- v0.6.5 / WV-D-105
                    })
                end
            end
        end
        bank[bag] = list
    end
    return bank
end

-- v0.4.3: capture the character's currently-equipped gear. Walks the 17
-- equipment slots that matter (skips shirt slot 4 and tabard slot 19 --
-- cosmetic, never a gear-progression concern). Returns a { [slotID] = entry }
-- table where entry has itemID, ilvl, minLevel, quality, name, link,
-- equipLoc. Empty slots contribute nil so the upgrade scan sees "anything is
-- an upgrade" for them.
local EQUIP_SLOTS = { 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18 }

local function CaptureEquipped()
    local eq = {}
    if not GetInventoryItemLink then return eq end
    for _, slot in ipairs(EQUIP_SLOTS) do
        local link = GetInventoryItemLink("player", slot)
        if link then
            local itemID = tonumber(link:match("item:(%d+)"))
            local name, _, quality, ilvl, minLevel, itype, subType, _, equipLoc
            if itemID and GetItemInfo then
                name, _, quality, ilvl, minLevel, itype, subType, _, equipLoc =
                    GetItemInfo(link)
            end
            eq[slot] = {
                itemID   = itemID,
                link     = link,
                name     = name,
                quality  = quality,
                ilvl     = ilvl or 0,
                minLevel = minLevel or 0,
                type     = itype,
                subType  = subType,
                equipLoc = equipLoc,
            }
        end
    end
    return eq
end

-- v0.4.2: capture the current character's mailbox contents. Only meaningful
-- while the mailbox is open (Blizzard restriction, same as bank/tradeskill).
-- Vanilla exposes up to the first 50 messages; each message has 0..12
-- attachments. Returns a list of message tables.
-- Note: mail expires after 30 days -- items in mail beyond then are
-- auto-returned or destroyed. daysLeft in each entry surfaces how close
-- each message is to that limit.
local MAIL_MAX_ATTACHMENTS = 12   -- ATTACHMENTS_MAX_SEND on Vanilla

local function CaptureMail()
    if not GetInboxNumItems or not GetInboxHeaderInfo then return {} end
    local list = {}
    local n = GetInboxNumItems() or 0
    for i = 1, n do
        local _, _, sender, subject, money, _, daysLeft, itemCount, wasRead =
            GetInboxHeaderInfo(i)
        local msg = {
            sender      = sender,
            subject     = subject,
            money       = money or 0,
            daysLeft    = daysLeft,
            wasRead     = wasRead and true or false,
            attachments = {},
        }
        if GetInboxItem and itemCount and itemCount > 0 then
            for j = 1, MAIL_MAX_ATTACHMENTS do
                local itemName, itemID, _, count, quality = GetInboxItem(i, j)
                if itemID then
                    local link
                    if GetInboxItemLink then link = GetInboxItemLink(i, j) end
                    -- v0.4.3.14: pass link to GetItemInfo so we get the
                    -- suffix-inclusive name; overwrite itemName (which
                    -- GetInboxItem sometimes returns as the base name).
                    local fullName, itemType, itemSubType, itemEquipLoc, itemLevel, itemMinLevel
                    if GetItemInfo then
                        fullName, _, _, itemLevel, itemMinLevel, itemType, itemSubType, _, itemEquipLoc =
                            GetItemInfo(link or itemID)
                    end
                    table.insert(msg.attachments, {
                        itemID   = itemID,
                        name     = fullName or itemName,
                        count    = count or 1,
                        quality  = quality,
                        link     = link,
                        type     = itemType,
                        subType  = itemSubType,
                        equipLoc = itemEquipLoc,
                        ilvl     = itemLevel,     -- v0.4.3
                        minLevel = itemMinLevel,  -- v0.4.3
                    })
                end
            end
        end
        table.insert(list, msg)
    end
    return list
end

-- Iterate every stored item across every character and call
-- GetItemInfo(itemID) to trigger the client's async item-cache load.
-- Helps legacy entries (captured before v0.1.9 without stored
-- descriptors) resolve within a few seconds of session start, without
-- requiring the owning character to be re-logged.
local function WarmItemCache()
    if not GetItemInfo then return end
    for _, ch in pairs(SanctumDB.characters or {}) do
        for _, bag in pairs(ch.bags or {}) do
            for _, item in ipairs(bag) do
                if item and item.itemID then
                    GetItemInfo(item.itemID)  -- fire-and-forget; return value ignored
                end
            end
        end
        -- v0.4.1: also warm bank items so cross-character bank views resolve.
        for _, bag in pairs(ch.bank or {}) do
            for _, item in ipairs(bag) do
                if item and item.itemID then
                    GetItemInfo(item.itemID)
                end
            end
        end
        -- v0.4.2: warm mail attachment items too.
        for _, msg in ipairs(ch.mail or {}) do
            for _, a in ipairs(msg.attachments or {}) do
                if a and a.itemID then
                    GetItemInfo(a.itemID)
                end
            end
        end
        -- v0.4.3: warm equipped items so the Upgrades scan can compare ilvl
        -- against equipped gear for cross-character targets.
        for _, item in pairs(ch.equipped or {}) do
            if item and item.itemID then
                GetItemInfo(item.itemID)
            end
        end
    end
end

-- Return the "containing zone" via C_Map. On Classic Era 1.15.x the
-- zone-text APIs collapse to the innermost named area at inns and other
-- spots (see Knowledge_Base.md §6.5), while the map system correctly
-- reports the containing zone as the current map. So the answer is the
-- current map's name, not its parent -- v0.1.4 got this backwards.
--
-- mapType values: 0 Cosmic, 1 World, 2 Continent, 3 Zone, 4 Dungeon,
--                 5 Micro, 6 Orphan.
local function GetParentZone()
    if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo) then return "" end
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then return "" end
    local info = C_Map.GetMapInfo(mapID)
    if not info then return "" end
    -- Zone (3) or Dungeon (4): the map name IS the containing area.
    if info.mapType == 3 or info.mapType == 4 then
        return info.name or ""
    end
    -- Micro (5): walk up to the nearest Zone for a broader label.
    if info.mapType == 5 then
        local nextID = info.parentMapID
        local safety = 0
        while nextID and nextID > 0 and safety < 8 do
            local parent = C_Map.GetMapInfo(nextID)
            if not parent then return "" end
            if parent.mapType == 3 then return parent.name or "" end
            nextID = parent.parentMapID
            safety = safety + 1
        end
    end
    -- Cosmic/World/Continent/Orphan: too broad or unusable; skip.
    return ""
end

local function CaptureCurrent()
    local key = CurrentKey()
    local _, classFile = UnitClass("player")
    SanctumDB.characters = SanctumDB.characters or {}
    -- Preserve fields that aren't rewritten here (instances -- filled by
    -- CaptureInstances on the UPDATE_INSTANCE_INFO event; bank -- filled by
    -- CaptureBankNow on BANKFRAME_OPENED; both are async from this path).
    -- Additive per WV-B-004.
    local existing = SanctumDB.characters[key] or {}
    SanctumDB.characters[key] = {
        realm       = GetRealmName() or "?",
        name        = UnitName("player") or "?",
        class       = classFile or "PRIEST",
        faction     = UnitFactionGroup("player") or "Neutral",
        level       = UnitLevel("player") or 0,
        gold        = GetMoney() or 0,
        bags        = CaptureBags(),
        equipped    = CaptureEquipped(),  -- v0.4.3
        professions = CaptureProfessions(existing.professions),  -- v0.2.0; v0.4.3.9 preserves recipes
        zone        = (GetZoneText and GetZoneText()) or "",
        subZone     = (GetSubZoneText and GetSubZoneText()) or "",
        parentZone  = GetParentZone(),
        -- v0.4.0: rested XP snapshot. GetXPExhaustion returns nil when
        -- there's no accumulated rested XP; treat as 0. UnitXPMax returns
        -- 0 at max level (60 in Vanilla) -- the renderer shows "max lvl".
        restedXP    = (GetXPExhaustion and GetXPExhaustion()) or 0,
        maxXP       = (UnitXPMax and UnitXPMax("player")) or 0,
        -- Preserve instances between CaptureCurrent calls -- filled by the
        -- UPDATE_INSTANCE_INFO handler, not here.
        instances   = existing.instances,
        -- v0.4.1: preserve bank between CaptureCurrent calls -- filled by
        -- CaptureBankNow when the bank window is open. bankUpdatedAt lets
        -- the display show how stale the bank snapshot is.
        bank            = existing.bank,
        bankUpdatedAt   = existing.bankUpdatedAt,
        -- v0.4.2: same preservation pattern for mail.
        mail            = existing.mail,
        mailUpdatedAt   = existing.mailUpdatedAt,
        -- WV-D-146: same preservation pattern for worldBuffs and
        -- cooldowns. Both are written by ASYNC events (UNIT_AURA for
        -- worldBuffs via S.CaptureWorldBuffs; TRADE_SKILL_UPDATE for
        -- cooldowns) and would otherwise be wiped every time
        -- CaptureCurrent replaces this record (PLAYER_LOGOUT being
        -- the fatal one -- the wipe happens right before SVs flush,
        -- so the disk always ended up with worldBuffs = nil despite
        -- a healthy capture path). Same class as `bank` and `mail`.
        worldBuffs      = existing.worldBuffs,
        cooldowns       = existing.cooldowns,
        updatedAt       = time(),
    }
end

-- v0.4.1: capture bank content for the current character. Only meaningful
-- while the bank window is open; the caller (event handler) guarantees that.
local function CaptureBankNow()
    local key = CurrentKey()
    SanctumDB.characters = SanctumDB.characters or {}
    local d = SanctumDB.characters[key]
    if not d then return end   -- CaptureCurrent hasn't run yet; skip
    d.bank          = CaptureBank()
    d.bankUpdatedAt = time()
end

-- v0.4.2: capture mailbox content for the current character. Same "window
-- must be open" constraint as bank -- caller (MAIL_SHOW / MAIL_INBOX_UPDATE
-- event handler) guarantees that.
local function CaptureMailNow()
    local key = CurrentKey()
    SanctumDB.characters = SanctumDB.characters or {}
    local d = SanctumDB.characters[key]
    if not d then return end
    d.mail          = CaptureMail()
    d.mailUpdatedAt = time()
end

-- v0.4.0: capture the player's saved-instance (raid/dungeon lockout) list.
-- Data is only reliable after RequestRaidInfo() -> UPDATE_INSTANCE_INFO
-- fires, so this is called from the event handler rather than eagerly.
-- resetAt is stored as an absolute timestamp so future sessions can compute
-- "time until reset" without needing the capture-time delta.
local function CaptureInstances()
    if not GetNumSavedInstances or not GetSavedInstanceInfo then return end
    local key = CurrentKey()
    SanctumDB.characters = SanctumDB.characters or {}
    local d = SanctumDB.characters[key]
    if not d then return end   -- CaptureCurrent hasn't run yet; skip

    local list = {}
    local now  = time()
    local n    = GetNumSavedInstances() or 0
    for i = 1, n do
        -- v0.7.8 / WV-D-117: Classic Era 1.15.x returns 12 values, not 11.
        -- The extra slot is instanceIDMostSig at position 7, between
        -- extended and isRaid. Previous comment/destructuring omitted it,
        -- so isRaid/maxBosses/defeatedBosses each read one position too
        -- early -- isRaid got instanceIDMostSig (truthy number, always
        -- reported "true" even for dungeons), maxBosses got difficultyName
        -- ("Normal" string), defeatedBosses got numEncounters. First
        -- Cooldowns-tab render for a saved char crashed at line 3978
        -- with "attempt to compare number with string" on the
        -- "Normal" > 0 test. Correct Classic Era signature:
        --   name, id, reset, difficulty, locked, extended,
        --   instanceIDMostSig, isRaid, maxPlayers, difficultyName,
        --   numEncounters, encounterProgress
        local name, _, reset, _, locked, _, _, isRaid, _, _, maxBosses, defeatedBosses = GetSavedInstanceInfo(i)
        -- Skip already-expired entries (reset == 0 or in the past) and
        -- unlocked entries (locked == false / nil means the toon isn't
        -- actually saved). WoW sometimes reports 0-reset entries for very
        -- recently-expired locks; the filter tidies them up.
        if name and reset and reset > 0 and locked then
            table.insert(list, {
                name           = name,
                resetAt        = now + reset,
                isRaid         = isRaid and true or false,
                maxBosses      = maxBosses or 0,
                defeatedBosses = defeatedBosses or 0,
            })
        end
    end
    d.instances = list
end

-- ---------------------------------------------------------------------------
-- Display (live overlay for current character)
-- ---------------------------------------------------------------------------

local function SlotCount(bags)
    local n = 0
    for _, bag in pairs(bags or {}) do n = n + #bag end
    return n
end

-- v0.4.2: total attachment count across all mail messages.
function S.MailAttachmentCount(mail)  -- v0.6.2 / WV-D-096 moved from module-scope local
    local n = 0
    for _, msg in ipairs(mail or {}) do
        n = n + #(msg.attachments or {})
    end
    return n
end

-- v0.4.2: number of mail messages that actually carry attachments (money-
-- only mail from AH is skipped in the "N items in M messages" summary).
function S.MailMessageWithAttachmentsCount(mail)  -- v0.6.2 / WV-D-096 moved from module-scope local
    local n = 0
    for _, msg in ipairs(mail or {}) do
        if msg.attachments and #msg.attachments > 0 then n = n + 1 end
    end
    return n
end

-- v0.4.2: flatten all mail attachments into a single item list for the
-- Mail-section icon grid. Preserves mail order (oldest first, per Vanilla
-- inbox ordering) so items about to expire tend to appear at the top.
function S.BuildMailFlat(mail)  -- v0.6.2 / WV-D-096 moved from module-scope local
    local flat = {}
    for _, msg in ipairs(mail or {}) do
        for _, a in ipairs(msg.attachments or {}) do
            table.insert(flat, {
                itemID  = a.itemID,
                count   = a.count or 1,
                link    = a.link,
                name    = a.name,
                type    = a.type,
                subType = a.subType,
            })
        end
    end
    return flat
end

function S.FormatAge(ts)  -- v0.6.2 / WV-D-096 moved from module-scope local
    if not ts or ts == 0 then return "-" end
    local dt = time() - ts
    if     dt < 60             then return "just now"
    elseif dt < 3600           then return string.format("%dm ago", math.floor(dt / 60))
    elseif dt < 86400          then return string.format("%dh ago", math.floor(dt / 3600))
    elseif dt < 30 * 86400     then return string.format("%dd ago", math.floor(dt / 86400))
    else                            return date("%Y-%m-%d", ts)
    end
end

-- Format the location for display. Priorities:
--   1. If subZone exists and differs from zone: "subZone / zone"
--      (the classic city-district case: "The Trade District / Stormwind City")
--   2. Else if parentZone exists and differs from zone: "zone / parentZone"
--      (the 1.15.x inn quirk: "Lion's Pride Inn / Elwynn Forest")
--   3. Else: just zone (outdoors in a plain zone).
local function FormatLocation(zone, subZone, parentZone)
    zone       = zone       or ""
    subZone    = subZone    or ""
    parentZone = parentZone or ""
    if subZone ~= "" and zone ~= "" and subZone ~= zone then
        return subZone .. " / " .. zone
    end
    if parentZone ~= "" and zone ~= "" and parentZone ~= zone then
        return zone .. " / " .. parentZone
    end
    if subZone ~= "" then return subZone end
    return zone
end

-- Resolve an itemEquipLoc string ("INVTYPE_HEAD") to human text ("Head").
-- Blizzard exposes these as globals; fall back to the raw token if a real
-- slot has no localization, but hide the non-equip sentinels entirely.
local function EquipSlotText(equipLoc)
    if not equipLoc or equipLoc == "" then return "" end
    if equipLoc == "INVTYPE_NON_EQUIP"
        or equipLoc == "INVTYPE_NON_EQUIP_IGNORE"
        or equipLoc == "INVTYPE_BAG" then
        return ""
    end
    return _G[equipLoc] or equipLoc
end

-- Build a human-readable descriptor from GetItemInfo results.
-- Collapses duplicate type/subType (Vanilla often reports Consumable/Consumable
-- for basic potions and food); omits slot when the item is not equippable.
function S.FormatItemDescriptor(itemType, itemSubType, itemEquipLoc)  -- v0.6.2 / WV-D-096 moved from module-scope local (0 call sites — kept for future use)
    local parts = {}
    if itemType and itemType ~= "" then table.insert(parts, itemType) end
    if itemSubType and itemSubType ~= "" and itemSubType ~= itemType then
        table.insert(parts, itemSubType)
    end
    local slot = EquipSlotText(itemEquipLoc)
    if slot ~= "" then table.insert(parts, slot) end
    return table.concat(parts, " / ")
end

-- Flatten bags into a single list and sort per WV-D-014 priority:
--   Weapon > Armor > Recipe > Consumable > Trade Goods > Quest >
--   Miscellaneous > other-alpha; then within-type alphabetical by
--   subType -> slot -> name. Item descriptors are resolved at call
--   time via GetItemInfo (display-time enrichment, WV-D-010).
--
-- Used by AppendItemsLog (for the log + chat printout) and RenderBags
-- (for the UI bag grid) so both surfaces show the same order.
local function BuildSortedItems(bags)
    local flat = {}
    -- v0.4.1 fix: iterate over the bag IDs the passed structure actually has
    -- (pairs, not hardcoded 0..4). Bank uses IDs -1 and 5..11, and the old
    -- hardcoded range skipped every bank slot -- so bag-side render worked
    -- but bank-side counted as empty (roster showed "38 / 4" via SlotCount
    -- but the bag view header showed "0 bank" because it went through here).
    for _, bag in pairs(bags or {}) do
        for _, item in ipairs(bag) do
            -- v0.1.9: prefer descriptors stored at capture time (durable
            -- across cross-character views); fall back to GetItemInfo for
            -- entries captured before v0.1.9 (works if the current
            -- session's cache happens to have the item).
            local name         = item.name
            local itemType     = item.type
            local itemSubType  = item.subType
            local itemEquipLoc = item.equipLoc
            if not name and GetItemInfo then
                name, _, _, _, _, itemType, itemSubType, _, itemEquipLoc =
                    GetItemInfo(item.itemID)
            end
            table.insert(flat, {
                itemID  = item.itemID,
                count   = item.count or 1,
                link    = item.link,
                name    = name or ("[itemID:" .. item.itemID .. "]"),
                type    = itemType or "?",
                subType = itemSubType or "",
                slot    = EquipSlotText(itemEquipLoc),
            })
        end
    end
    table.sort(flat, function(a, b)
        local aOrder = S.TypeOrder(a.type)
        local bOrder = S.TypeOrder(b.type)
        if aOrder ~= bOrder then return aOrder < bOrder end
        if a.type ~= b.type then return a.type < b.type end
        if a.subType ~= b.subType then return a.subType < b.subType end
        if a.slot ~= b.slot then return a.slot < b.slot end
        return a.name < b.name
    end)
    return flat
end

-- Build a sorted, enriched flat item list for a character, append a
-- plain-text entry to SanctumItemsLog, and return the flat list so the
-- caller can render it to chat with item links if desired.
--   targetKey  string -- "Realm.Name" key into SanctumDB.characters
--   isLive     bool   -- if true, read bags live via CaptureBags();
--                        otherwise use the stored snapshot
-- Returns the flat list (or nil if the character is not stored).
--
-- The log stores PLAIN TEXT so an offline reader (Notepad on the
-- SavedVariables file) sees clean lines without WoW color escapes.
local function AppendItemsLog(targetKey, isLive)
    if not targetKey then return nil end
    local ch = (SanctumDB.characters or {})[targetKey]
    if not ch then return nil end

    local bags = isLive and CaptureBags() or ch.bags
    local flat = BuildSortedItems(bags)

    local lines = {}
    for _, it in ipairs(flat) do
        local parts = {}
        if it.type ~= "" then table.insert(parts, it.type) end
        if it.subType ~= "" and it.subType ~= it.type then
            table.insert(parts, it.subType)
        end
        if it.slot ~= "" then table.insert(parts, it.slot) end
        local descriptor = table.concat(parts, " / ")
        local suffix = (it.count > 1) and (" x" .. it.count) or ""
        table.insert(lines, string.format("  [%s] %s%s", descriptor, it.name, suffix))
    end

    table.insert(SanctumItemsLog, {
        timestamp    = time(),
        timestampStr = date("%Y-%m-%d %H:%M:%S", time()),
        character    = targetKey,
        header       = string.format("Sanctum items: %s -- %d items sorted by type", targetKey, #flat),
        lines        = lines,
    })
    while #SanctumItemsLog > GetItemsLogCap() do
        table.remove(SanctumItemsLog, 1)
    end

    return flat
end

local function CollectDisplay()
    local list = {}
    local currentKey = CurrentKey()
    local seen = {}

    for key, ch in pairs(SanctumDB.characters or {}) do
        -- v0.7.0 / WV-D-106: faction filter applied strictly, including
        -- to the current character (per operator's ask).
        if S.ShouldShowChar(ch) then
            table.insert(list, {
                key           = key,
                realm         = ch.realm,
                name          = ch.name,
                class         = ch.class,
                faction       = ch.faction,
                level         = ch.level,
                gold          = ch.gold,
                bags          = ch.bags,
                bank          = ch.bank,           -- v0.4.1
                bankUpdatedAt = ch.bankUpdatedAt,  -- v0.4.1
                mail          = ch.mail,           -- v0.4.2
                mailUpdatedAt = ch.mailUpdatedAt,  -- v0.4.2
                equipped      = ch.equipped,       -- v0.4.3
                zone          = ch.zone,
                subZone       = ch.subZone,
                parentZone    = ch.parentZone,
                restedXP      = ch.restedXP,       -- v0.4.0
                maxXP         = ch.maxXP,          -- v0.4.0
                instances     = ch.instances,      -- v0.4.0
                cooldowns     = ch.cooldowns,      -- v0.6.0 / WV-D-094
                worldBuffs    = ch.worldBuffs,     -- v0.7.17 / WV-D-142
                updatedAt     = ch.updatedAt,
                isCurrent     = (key == currentKey),
            })
        end
        seen[key] = true  -- mark seen regardless so the below branch doesn't dupe
    end

    -- Ensure the current character is always in the list, even before
    -- first capture -- BUT only if the faction filter admits them.
    -- Strict: Alliance current + Horde filter => current char is hidden.
    if not seen[currentKey] then
        local _, classFile = UnitClass("player")
        local liveFaction  = UnitFactionGroup("player") or "Neutral"
        local liveChar     = {
            key        = currentKey,
            realm      = GetRealmName() or "?",
            name       = UnitName("player") or "?",
            class      = classFile or "PRIEST",
            faction    = liveFaction,
            level      = UnitLevel("player") or 0,
            gold       = 0,
            bags       = {},
            zone       = (GetZoneText and GetZoneText()) or "",
            subZone    = (GetSubZoneText and GetSubZoneText()) or "",
            parentZone = GetParentZone(),
            updatedAt  = 0,
            isCurrent  = true,
        }
        if S.ShouldShowChar(liveChar) then
            table.insert(list, liveChar)
        end
    end

    -- Live-overlay the current character with fresh reads.
    for _, d in ipairs(list) do
        if d.isCurrent then
            d.level      = UnitLevel("player") or d.level
            d.gold       = GetMoney() or d.gold
            d.bags       = CaptureBags()
            d.zone       = (GetZoneText and GetZoneText()) or d.zone
            d.subZone    = (GetSubZoneText and GetSubZoneText()) or d.subZone
            d.parentZone = GetParentZone()
            -- v0.4.0: live rested XP for the current character.
            d.restedXP   = (GetXPExhaustion and GetXPExhaustion()) or 0
            d.maxXP      = (UnitXPMax and UnitXPMax("player")) or d.maxXP or 0
            -- v0.4.3: live equipped snapshot for the current character.
            d.equipped   = CaptureEquipped()
            d.updatedAt  = time()
        end
    end

    -- Sort by the operator-configurable roster sort mode (v0.3.0).
    -- Defaults to name-alphabetical. Options in Settings tab or via
    -- SanctumDB.ui.rosterSort directly.
    table.sort(list, GetRosterSortFn())

    return list
end

-- ---------------------------------------------------------------------------
-- UI
-- ---------------------------------------------------------------------------

local frame = CreateFrame("Frame", "SanctumFrame", UIParent, "BackdropTemplate")
frame:SetSize(FRAME_W, FRAME_H)
frame:SetFrameStrata("DIALOG")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetClampedToScreen(true)
frame:Hide()

-- v0.7.10 / WV-D-134: Escape closes the Sanctum window. Blizzard's key
-- handler for Escape iterates the UISpecialFrames global table and calls
-- :Hide() on the first visible frame whose *global name* appears there.
-- The frame was already named "SanctumFrame" at CreateFrame time (see the
-- second argument above), so we only need the tinsert. Standard CurseForge
-- addon convention; every polished addon supports it. Safe on repeat load
-- because Blizzard's handler tolerates duplicate entries (it just checks
-- visibility and hides the first hit), but we guard anyway.
if UISpecialFrames then
    local already = false
    for _, name in ipairs(UISpecialFrames) do
        if name == "SanctumFrame" then already = true; break end
    end
    if not already then tinsert(UISpecialFrames, "SanctumFrame") end
end

-- v0.7.6 / WV-D-115: pluggable backdrop -- Transparent (default; tiled
-- tooltip background at 0.85 alpha, world shows faintly through) or Solid
-- (WHITE8X8 flat texture at 1.0 alpha, opaque black). Called at file load
-- with the default (SanctumDB not yet populated), re-called from ADDON_LOADED
-- once the persisted setting is available, and re-called from SetBackground
-- when the Settings-tab radio changes. Safe to call repeatedly -- SetBackdrop
-- fully replaces the previous backdrop each call. WV-B-001 guard for the
-- Classic-Era 1.15 API (BackdropTemplate ships with .SetBackdrop, but the
-- check costs nothing).
--
-- v0.7.7 / WV-D-116: hung off the S namespace table rather than a module
-- local, per WV-B-010 (the Lua 5.1 200-local ceiling had fired at v0.7.6
-- because bgButtons + BG_OPTIONS + SetBackground + ApplyBackground + grp5
-- + h5 were six new file-scope locals on top of an already-heavy chunk).
S.ApplyBackground = function()
    if not frame.SetBackdrop then return end
    local mode = (SanctumDB and SanctumDB.ui and SanctumDB.ui.background) or "transparent"
    if mode == "solid" then
        frame:SetBackdrop({
            bgFile   = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile     = false, edgeSize = 12,
            insets   = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        frame:SetBackdropColor(0, 0, 0, 1.0)
    else  -- "transparent" or any unrecognised value falls back to the default
        frame:SetBackdrop({
            bgFile   = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile     = true, tileSize = 16, edgeSize = 12,
            insets   = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        frame:SetBackdropColor(0, 0, 0, 0.85)
    end
end
S.ApplyBackground()  -- initial paint at file-load time; re-applied from ADDON_LOADED

frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local p, _, rp, x, y = self:GetPoint(1)
    SanctumDB.ui.point         = p
    SanctumDB.ui.relativePoint = rp
    SanctumDB.ui.x             = x
    SanctumDB.ui.y             = y
end)

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", frame, "TOP", 0, -10)
-- v0.5.4 / WV-D-090: read version from TOC via metadata rather than
-- hardcoding here (matches Reliquary title pattern). Same two-branch
-- probe as Reliquary WV-D-084 -- Classic Era 1.15.x deprecated the
-- global GetAddOnMetadata and moved it to C_AddOns.GetAddOnMetadata.
-- Fall back to the global for older clients. WV-B-001 guards.
-- Wrapped in an IIFE so the temporary `v` local lives in the anonymous
-- function's frame instead of the module main chunk -- Sanctum.lua is
-- back at Lua 5.1's 200-local ceiling (fourth occurrence: WV-D-046,
-- WV-D-050, WV-D-087, and this hit). Same discipline as WV-D-087's
-- "attach to an existing module frame" fix -- move the local out of the
-- main chunk's frame rather than adding to it.
title:SetText((function()
    local v
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        v = C_AddOns.GetAddOnMetadata("Sanctum", "Version")
    elseif GetAddOnMetadata then
        v = GetAddOnMetadata("Sanctum", "Version")
    end
    return "|cff9cd3ffSanctum|r  |cff888888v" .. (v or "?") .. "|r"
end)())

local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)

-- ---------------------------------------------------------------------------
-- Tabs (v0.3.0): Bags | Crafting | Settings
-- ---------------------------------------------------------------------------

local tabs        = {}  -- id -> button frame
local tabContents = {}  -- id -> content container frame
local SelectTab           -- forward declaration
local RenderList          -- forward declaration (roster in bags tab)
local RenderBags          -- forward declaration (bag grid in bags tab)
local RenderCrafting      -- forward declaration
local RenderReagents      -- forward declaration (v0.3.2.2)
local RenderCooldowns     -- forward declaration (v0.4.0)
local RenderUpgrades      -- forward declaration (v0.4.3)
local RenderSettings      -- forward declaration
local ApplyRosterSortUI   -- forward declaration

-- Content containers -- one per tab. All positioned to cover the area
-- below the tab bar; only the active one is Show()n at any time.
local function MakeTabContent()
    local c = CreateFrame("Frame", nil, frame)
    c:SetPoint("TOPLEFT",     frame, "TOPLEFT",     12, CONTENT_TOP)
    c:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 12)
    c:Hide()
    return c
end

local bagsContent      = MakeTabContent()
local craftingContent  = MakeTabContent()
local reagentsContent  = MakeTabContent()  -- v0.3.2.2: reagent cross-check tab
local cooldownsContent = MakeTabContent()  -- v0.4.0: instance lockouts + rested XP
local upgradesContent  = MakeTabContent()  -- v0.4.3: gear upgrade scan
local settingsContent  = MakeTabContent()

tabContents.bags      = bagsContent
tabContents.crafting  = craftingContent
tabContents.reagents  = reagentsContent
tabContents.cooldowns = cooldownsContent
tabContents.upgrades  = upgradesContent
tabContents.settings  = settingsContent

-- Tab buttons
local function CreateTabButton(id, label, xOffset)
    local tab = CreateFrame("Button", nil, frame)
    tab:SetSize(TAB_W, TAB_H)
    tab:SetPoint("TOPLEFT", frame, "TOPLEFT", 12 + xOffset, TAB_TOP)

    tab.bg = tab:CreateTexture(nil, "BACKGROUND")
    tab.bg:SetAllPoints(tab)
    tab.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)

    tab.label = tab:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    tab.label:SetPoint("CENTER", tab, "CENTER", 0, 0)
    tab.label:SetText(label)

    tab:SetScript("OnClick", function() SelectTab(id) end)
    tab:SetScript("OnEnter", function(self) self.bg:SetColorTexture(0.15, 0.20, 0.30, 0.7) end)
    tab:SetScript("OnLeave", function(self)
        local active = (SanctumDB and SanctumDB.ui and SanctumDB.ui.activeTab) or "bags"
        if id == active then
            self.bg:SetColorTexture(0.20, 0.30, 0.45, 0.85)
        else
            self.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)
        end
    end)

    tabs[id] = tab
    return tab
end

-- v0.7.15: tab order swap -- Upgrades moved before Cooldowns per operator
-- ask. Upgrades is a more frequently-consulted tab (gear planning across
-- alts) than Cooldowns (once-a-week raid check), so it makes sense for
-- it to sit closer to the leftmost tabs. Slot indices in the CreateTabButton
-- calls below drive left-to-right x-offset; ids and content-frame names
-- are unchanged so SavedVariables and internal references keep working.
CreateTabButton("bags",      "Bags",      0)
CreateTabButton("crafting",  "Crafting",  TAB_W + 4)
CreateTabButton("reagents",  "Reagents",  (TAB_W + 4) * 2)  -- v0.3.2.2
CreateTabButton("upgrades",  "Upgrades",  (TAB_W + 4) * 3)  -- v0.4.3 / v0.7.15 order swap
CreateTabButton("cooldowns", "Cooldowns", (TAB_W + 4) * 4)  -- v0.4.0 / v0.7.15 order swap
CreateTabButton("settings",  "Settings",  (TAB_W + 4) * 5)

SelectTab = function(id)
    if not tabContents[id] then id = "bags" end
    for tid, tab in pairs(tabs) do
        if tid == id then
            tab.label:SetTextColor(0.6, 0.83, 1.0)  -- Sanctum blue
            tab.bg:SetColorTexture(0.20, 0.30, 0.45, 0.85)
        else
            tab.label:SetTextColor(0.7, 0.7, 0.7)
            tab.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)
        end
    end
    for cid, content in pairs(tabContents) do
        if cid == id then content:Show() else content:Hide() end
    end
    if SanctumDB and SanctumDB.ui then SanctumDB.ui.activeTab = id end

    -- Populate content when tab is selected
    if     id == "bags"      then if RenderList      then RenderList()      end
                                  if RenderBags      then RenderBags()      end
    elseif id == "crafting"  then if RenderCrafting  then RenderCrafting()  end
    elseif id == "reagents"  then if RenderReagents  then RenderReagents()  end
    elseif id == "cooldowns" then
        -- v0.4.0: kick a raid-info refresh whenever the operator opens the
        -- Cooldowns tab so they see current data (a boss killed since login
        -- would otherwise not appear until the next PLAYER_LOGIN).
        if RequestRaidInfo then RequestRaidInfo() end
        if RenderCooldowns then RenderCooldowns() end
    elseif id == "upgrades"  then if RenderUpgrades  then RenderUpgrades()  end
    elseif id == "settings"  then if RenderSettings  then RenderSettings()  end
    end
end

-- ---------------------------------------------------------------------------
-- Scroll-area helpers (v0.3.1.2)
-- ---------------------------------------------------------------------------
-- Every scrollable region in Sanctum -- Crafting content, Bags roster,
-- Bags grid, later banks/etc -- uses the same shape: a ScrollFrame with a
-- child holding real content, a 12 px custom slider on the right, and
-- mouse-wheel over the scroll area. MakeScrollArea builds all four wired
-- together; UpdateScrollSlider is called at the end of each render to size
-- the child, clamp the slider range, and show/hide the slider based on
-- whether content actually overflows.

local SCROLL_SLIDER_W    = 12
local SCROLL_SLIDER_GAP  = 4
local SCROLL_RESERVE     = SCROLL_SLIDER_W + SCROLL_SLIDER_GAP + 2

-- Build a scroll region inside `parent`. The caller is responsible for
-- anchoring the returned scrollFrame (via SetPoint / SetHeight); the slider
-- is already anchored to the scrollFrame's right edge, so it follows
-- automatically whenever the scrollFrame is positioned.
--
-- Returns: scrollFrame, scrollChild, slider.
local function MakeScrollArea(parent)
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    scroll:EnableMouseWheel(true)

    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(1, 1)  -- resized on each render
    scroll:SetScrollChild(child)

    local slider = CreateFrame("Slider", nil, parent)
    slider:SetPoint("TOPLEFT",    scroll, "TOPRIGHT",    SCROLL_SLIDER_GAP, 0)
    slider:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", SCROLL_SLIDER_GAP, 0)
    slider:SetWidth(SCROLL_SLIDER_W)
    slider:SetOrientation("VERTICAL")
    slider:SetMinMaxValues(0, 0)
    slider:SetValueStep(1)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    slider:SetValue(0)

    local sliderBG = slider:CreateTexture(nil, "BACKGROUND")
    sliderBG:SetAllPoints(slider)
    sliderBG:SetColorTexture(0.10, 0.10, 0.15, 0.55)

    local thumb = slider:CreateTexture(nil, "ARTWORK")
    thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
    thumb:SetSize(SCROLL_SLIDER_W, 30)
    thumb:SetVertexColor(0.30, 0.45, 0.60, 0.9)
    slider:SetThumbTexture(thumb)
    slider:Hide()

    slider:SetScript("OnValueChanged", function(self, value)
        scroll:SetVerticalScroll(value)
    end)

    scroll:SetScript("OnMouseWheel", function(_, delta)
        local _, maxV = slider:GetMinMaxValues()
        if maxV <= 0 then return end
        local step = 32
        local cur  = slider:GetValue()
        local newV = cur - delta * step
        if newV < 0    then newV = 0    end
        if newV > maxV then newV = maxV end
        slider:SetValue(newV)
    end)

    return scroll, child, slider
end

-- Size the scroll child to `totalContentHeight`, update slider range,
-- show/hide the slider based on whether overflow exists, clamp value.
local function UpdateScrollSlider(scroll, child, slider, contentWidth, totalContentHeight)
    local totalH   = math.max(1, totalContentHeight)
    local viewH    = scroll:GetHeight()
    local overflow = math.max(0, totalH - viewH)
    child:SetSize(contentWidth, totalH)
    slider:SetMinMaxValues(0, overflow)
    if overflow > 0 then
        slider:Show()
        if slider:GetValue() > overflow then slider:SetValue(overflow) end
    else
        slider:Hide()
        slider:SetValue(0)
        scroll:SetVerticalScroll(0)
    end
end

-- ---------------------------------------------------------------------------
-- Bags tab content -- roster + bag grid (existing UI, moved inside bagsContent)
-- ---------------------------------------------------------------------------

-- v0.3.1.2: the roster (character list) is now scrollable. listScroll is
-- the fixed-height viewport; listAnchor is the scroll child that grows with
-- the roster and clips into listScroll for display. Rows still parent to
-- listAnchor -- no changes to GetRow / RenderList's row logic.
local listScroll, listAnchor, listSlider = MakeScrollArea(bagsContent)
listScroll:SetPoint("TOPLEFT",  bagsContent, "TOPLEFT",  0, 0)
listScroll:SetPoint("TOPRIGHT", bagsContent, "TOPRIGHT", -SCROLL_RESERVE, 0)
listScroll:SetHeight(LIST_H)

-- v0.7.9 / WV-D-133: dim one-line hint below the roster telling the
-- operator that right-click removes a character. Right-click has no other
-- visual affordance in Sanctum (no cursor change, no per-row marker) so
-- without this text the delete path is undiscoverable. GameFontDisableSmall
-- (10pt muted gray) reads as a hint rather than a control -- the same
-- weight as the other muted secondary text elsewhere in the addon (row
-- age, item log timestamps). Anchored to bagsContent (not listAnchor) so
-- it doesn't scroll with the roster.
local rosterHint = bagsContent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
rosterHint:SetPoint("TOPLEFT", listScroll, "BOTTOMLEFT", 4, -2)
rosterHint:SetText("Right-click a character to remove")

-- v0.3.1.2: the bag grid is now scrollable too, for future-proofing against
-- banks (up to ~100 items) and to keep the pattern consistent. bagScroll is
-- the viewport pinned below the roster; bagAnchor is the scroll child that
-- holds the header FontString + item cell grid.
-- v0.7.9 / WV-D-133: TOPLEFT y-offset shifted -12 -> -24 to make room
-- for the rosterHint text above without reducing bag grid area (the
-- hint occupies ~12 px including its 2 px inset).
local bagScroll, bagAnchor, bagSlider = MakeScrollArea(bagsContent)
bagScroll:SetPoint("TOPLEFT",     listScroll,  "BOTTOMLEFT",  0, -24)
bagScroll:SetPoint("BOTTOMRIGHT", bagsContent, "BOTTOMRIGHT", -SCROLL_RESERVE, 0)

local bagHeader = bagAnchor:CreateFontString(nil, "OVERLAY", "GameFontNormal")
bagHeader:SetPoint("TOPLEFT", bagAnchor, "TOPLEFT", 0, 0)
bagHeader:SetText("Select a character above.")

-- v0.4.1: bank section -- a thin separator + "Bank (N items)" label +
-- the bank cells (reusing the shared cellPool at higher indices). All three
-- get positioned dynamically in RenderBags based on how many bag rows the
-- selected character has; hidden when the character has no captured bank.
local bankSep = bagAnchor:CreateTexture(nil, "ARTWORK")
bankSep:SetHeight(1)
bankSep:SetColorTexture(0.35, 0.35, 0.40, 0.5)
bankSep:Hide()

local bankHeader = bagAnchor:CreateFontString(nil, "OVERLAY", "GameFontNormal")
bankHeader:SetJustifyH("LEFT")
bankHeader:SetTextColor(0.61, 0.83, 1.0)  -- Sanctum blue
bankHeader:Hide()

-- v0.4.2: mail section -- same divider + label + grid pattern as bank.
local mailSep = bagAnchor:CreateTexture(nil, "ARTWORK")
mailSep:SetHeight(1)
mailSep:SetColorTexture(0.35, 0.35, 0.40, 0.5)
mailSep:Hide()

local mailHeader = bagAnchor:CreateFontString(nil, "OVERLAY", "GameFontNormal")
mailHeader:SetJustifyH("LEFT")
mailHeader:SetTextColor(0.61, 0.83, 1.0)  -- Sanctum blue
mailHeader:Hide()

-- v0.3.1.2: same reason as the Crafting tab's OnShow -- first-render at
-- ADDON_LOADED runs while the frame is still hidden, so GetWidth() returns 0
-- and the scroll children use their fallback size. Re-render on first show
-- so the layout picks up real dimensions (RenderList and RenderBags are
-- forward-declared file-scope locals, assigned lower in the file).
bagsContent:SetScript("OnShow", function()
    if RenderList then RenderList() end
    if RenderBags then RenderBags() end
end)

-- ---------------------------------------------------------------------------
-- Crafting tab content (v0.3.0: profession list per character;
--                        v0.3.0.1: profession-header + indented toon rows;
--                        v0.3.1: adds " N recipes" suffix per toon;
--                        v0.3.1.1: scrollable content area, mouse wheel + slider)
-- ---------------------------------------------------------------------------

local craftingHeader = craftingContent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
craftingHeader:SetPoint("TOPLEFT", craftingContent, "TOPLEFT", 0, 0)
craftingHeader:SetText("|cff9cd3ffProfessions across the account|r")

local craftingHint = craftingContent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
craftingHint:SetPoint("TOPLEFT",  craftingContent, "TOPLEFT",  0, -20)
craftingHint:SetPoint("TOPRIGHT", craftingContent, "TOPRIGHT", -16, -20)  -- keep clear of scrollbar
craftingHint:SetJustifyH("LEFT")
craftingHint:SetText("Pick a profession above to see per-toon skill + recipes. Hover a recipe for the tooltip; shift-click to link into chat. Open the profession window on each toon once to capture its recipes.")

-- v0.3.2: color codes for recipe difficulty tiers (Blizzard convention).
-- Used to tag each toon's difficulty in the Crafting tab recipe rows.
local DIFFICULTY_COLORS = {
    trivial   = "ff808080",  -- grey  -- can't skill up, easy craft
    easy      = "ff40bf40",  -- green -- may skill up rarely
    medium    = "ffffd100",  -- yellow-gold -- reliable skill-up
    optimal   = "ffff8040",  -- orange -- guaranteed skill-up
    difficult = "ffff4040",  -- red   -- can't craft yet (or wouldn't skill up)
}

-- v0.3.1.1: scroll frame + child that holds the profession/toon rows.
-- v0.3.1.2: reworked to use the shared MakeScrollArea helper.
-- craftingContent stays as the tab container (header + hint anchored to it);
-- everything below the hint scrolls in a separate region.
-- v0.5.0 / WV-D-086: bumped -46 → -76 to make room for the chip row that
-- now sits between the hint text and the scroll region.
-- v0.5.4 / WV-D-090: bumped -76 → -90 to make room for the horizontal
-- chip slider under the chip row (matches Upgrades tab layout: chip row
-- 22 + slider-gap 4 + slider 12 + trailing gap 6 = 44 px above scroll).
local CRAFT_SCROLL_TOP = -90
local CRAFT_LINE_H     = 16
local CRAFT_INDENT     = 16    -- toon-row indent under the profession header
-- v0.5.6 / WV-D-092: bumped 4 → CRAFT_LINE_H (16) so a full blank line
-- separates the toon summary block from the recipe list -- operator
-- wanted the two blocks visually distinct, the 4 px gap read as no gap.
local CRAFT_GAP        = 16    -- gap between the toon summary and recipe list

-- v0.5.0 / WV-D-086: profession chip row. One clickable chip per
-- profession that has captured data across the account. Click a chip
-- to show ONLY that profession's info panel below (was: all professions
-- stacked vertically, per v0.3.2's design). Selection persists via
-- SanctumDB.ui.crafting.profession so switching tabs preserves it.
--
-- v0.5.1 / WV-D-087: state attached to craftingContent (an existing
-- module-scope frame) instead of new module-scope locals to stay under
-- Lua 5.1's 200-local ceiling per WV-D-046 / WV-D-050. Chip factory
-- moved INSIDE RenderCrafting where the pool is consumed.
--
-- v0.5.4 / WV-D-090: replaced v0.5.3's wrap-to-two-rows layout with a
-- horizontal ScrollFrame + slider (same machinery Upgrades has used
-- since WV-D-041 / WV-D-042). Operator preferred the slider UX over the
-- second row on both Crafting and Reagents. `chipsAnchor` is now the
-- scroll child rather than a fixed-height Frame; scroll wrapper + slider
-- + slider textures all attached to `craftingContent` as fields so no
-- new module-scope locals are introduced (WV-D-050).
craftingContent.chipsScroll = CreateFrame("ScrollFrame", nil, craftingContent)
craftingContent.chipsScroll:SetPoint("TOPLEFT",  craftingContent, "TOPLEFT",  0, -46)
craftingContent.chipsScroll:SetPoint("TOPRIGHT", craftingContent, "TOPRIGHT", 0, -46)
craftingContent.chipsScroll:SetHeight(22)
craftingContent.chipsScroll:EnableMouseWheel(true)

craftingContent.chipsAnchor = CreateFrame("Frame", nil, craftingContent.chipsScroll)
craftingContent.chipsAnchor:SetSize(1, 22)   -- resized in RenderCrafting
craftingContent.chipsScroll:SetScrollChild(craftingContent.chipsAnchor)

craftingContent.chipsSlider = CreateFrame("Slider", nil, craftingContent)
craftingContent.chipsSlider:SetPoint("TOPLEFT",  craftingContent.chipsScroll, "BOTTOMLEFT",  0, -SCROLL_SLIDER_GAP)
craftingContent.chipsSlider:SetPoint("TOPRIGHT", craftingContent.chipsScroll, "BOTTOMRIGHT", 0, -SCROLL_SLIDER_GAP)
craftingContent.chipsSlider:SetHeight(SCROLL_SLIDER_W)
craftingContent.chipsSlider:SetOrientation("HORIZONTAL")
craftingContent.chipsSlider:SetMinMaxValues(0, 0)
craftingContent.chipsSlider:SetValueStep(1)
if craftingContent.chipsSlider.SetObeyStepOnDrag then craftingContent.chipsSlider:SetObeyStepOnDrag(true) end
craftingContent.chipsSlider:SetValue(0)

craftingContent.chipsSliderBG = craftingContent.chipsSlider:CreateTexture(nil, "BACKGROUND")
craftingContent.chipsSliderBG:SetAllPoints(craftingContent.chipsSlider)
craftingContent.chipsSliderBG:SetColorTexture(0.10, 0.10, 0.15, 0.55)

craftingContent.chipsThumb = craftingContent.chipsSlider:CreateTexture(nil, "ARTWORK")
craftingContent.chipsThumb:SetTexture("Interface\\Buttons\\WHITE8X8")
craftingContent.chipsThumb:SetSize(40, SCROLL_SLIDER_W)
craftingContent.chipsThumb:SetVertexColor(0.30, 0.45, 0.60, 0.9)
craftingContent.chipsSlider:SetThumbTexture(craftingContent.chipsThumb)
craftingContent.chipsSlider:Hide()

craftingContent.chipsSlider:SetScript("OnValueChanged", function(self, value)
    craftingContent.chipsScroll:SetHorizontalScroll(value)
end)

craftingContent.chipsScroll:SetScript("OnMouseWheel", function(_, delta)
    local range = craftingContent.chipsScroll:GetHorizontalScrollRange() or 0
    if range <= 0 then return end
    local cur   = craftingContent.chipsScroll:GetHorizontalScroll() or 0
    local step  = 80
    local newV  = cur - delta * step
    if newV < 0     then newV = 0     end
    if newV > range then newV = range end
    craftingContent.chipsScroll:SetHorizontalScroll(newV)
    if craftingContent.chipsSlider:IsShown() then craftingContent.chipsSlider:SetValue(newV) end
end)

craftingContent.chipPool = {}

local craftingScroll, craftingChild, craftingSlider = MakeScrollArea(craftingContent)
craftingScroll:SetPoint("TOPLEFT",     craftingContent, "TOPLEFT",     0, CRAFT_SCROLL_TOP)
-- v0.4.3.4: BOTTOMRIGHT inset by SCROLL_RESERVE so the vertical slider (which
-- anchors GAP px right of the scroll frame's right edge) sits INSIDE the
-- content frame rather than 4 px outside it. Bags/Reagents were already using
-- this pattern; Crafting/Cooldowns/Upgrades/Settings had the slider outside.
craftingScroll:SetPoint("BOTTOMRIGHT", craftingContent, "BOTTOMRIGHT", -SCROLL_RESERVE, 0)

-- Re-run the layout when the tab becomes visible for real. First-render at
-- ADDON_LOADED happens with the frame still hidden, so craftingScroll:GetWidth()
-- returns 0 and the layout uses its fallback width. Once the frame is shown,
-- OnShow gives us real dimensions to re-anchor against.
craftingContent:SetScript("OnShow", function()
    if RenderCrafting then RenderCrafting() end
end)

-- Pools for the three kinds of visual rows in the Crafting scroll child:
--   craftingHeaderPool     -- profession-name headers (Sanctum blue, single FontString)
--   craftingToonRowPool    -- per-toon summary row: Name / Level / Rank / RecipeCount
--   craftingRecipeRowPool  -- per-recipe row: Name / MinLvl / Known-toons-with-difficulty
-- v0.3.2.1 split craftingRowPool into two distinct pools so each profession
-- can render BOTH a toon-summary block (who has this profession, at what
-- skill/level, how many recipes they've captured) AND the deduped recipe
-- list below it.
local craftingHeaderPool    = {}
local craftingToonRowPool   = {}
local craftingRecipeRowPool = {}

RenderCrafting = function()
    -- v0.5.0 / WV-D-086: layout is now CHIP-DRIVEN (single-profession view)
    -- instead of the v0.3.2 all-professions-stacked-vertically layout.
    -- Operator + son requested it to mirror the Reagents-tab UX: pick a
    -- profession chip on top, see that profession's info panel below.
    --
    -- Per-profession block shape (unchanged from v0.3.2, just now rendered
    -- only for the selected profession):
    --   Header: "|cff9cd3ffProfName|r  (N unique recipes across M toons)"
    --   Toon summary rows: Name / Level / Rank / RecipeCount (sorted by rank desc)
    --   Recipe rows: Name / MinLvl / known-toons with difficulty tags
    --                (Button with hover-tooltip via GameTooltip:SetHyperlink
    --                 and shift-click via HandleModifiedItemClick; recipes
    --                 without an itemLink fall through and stay non-interactive)
    --
    -- Aggregation shape (extended in v0.5.0 with itemLink so recipe rows
    -- can render tooltips):
    --   byProfession[profName] = {
    --     chars = { { charName, class, rank, level, hasRecipes }, ... },
    --     recipes = {
    --       [recipeName] = {
    --         requiredLevel,
    --         itemLink,                 -- v0.5.0: first non-nil across toons
    --         known = { { charName, class, difficulty }, ... },
    --       },
    --     },
    --   }
    local byProfession = {}
    for _, ch in pairs(SanctumDB.characters or {}) do
      if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106: faction filter
        for _, p in ipairs(ch.professions or {}) do
            if p.name then
                local bp = byProfession[p.name]
                if not bp then
                    bp = { chars = {}, recipes = {} }
                    byProfession[p.name] = bp
                end
                table.insert(bp.chars, {
                    charName    = ch.name  or "?",
                    class       = ch.class,
                    level       = ch.level or 0,
                    rank        = p.rank    or 0,
                    maxRank     = p.maxRank or 0,
                    hasRecipes  = p.recipes and #p.recipes > 0,
                })
                if p.recipes then
                    for _, rec in ipairs(p.recipes) do
                        local key = rec.name
                        if key then
                            local agg = bp.recipes[key]
                            if not agg then
                                agg = { requiredLevel = rec.requiredLevel,
                                        itemLink      = rec.itemLink,   -- v0.5.0
                                        known         = {} }
                                bp.recipes[key] = agg
                            end
                            -- Prefer a non-nil requiredLevel if any toon captured one.
                            if not agg.requiredLevel and rec.requiredLevel then
                                agg.requiredLevel = rec.requiredLevel
                            end
                            -- v0.5.0: same for itemLink -- prefer first non-nil so
                            -- the recipe row can render an item tooltip on hover.
                            if not agg.itemLink and rec.itemLink then
                                agg.itemLink = rec.itemLink
                            end
                            table.insert(agg.known, {
                                charName   = ch.name or "?",
                                class      = ch.class,
                                difficulty = rec.difficulty or "medium",
                            })
                        end
                    end
                end
            end
        end
      end  -- v0.7.0 / WV-D-106: end faction-filter gate on `ch`
    end

    local profNames = {}
    for name in pairs(byProfession) do table.insert(profNames, name) end
    table.sort(profNames)

    -- v0.5.0 / v0.5.1: selection state + chip row. Persisted profession
    -- that no longer has captured data falls back to the first available;
    -- first open of a fresh install lands on the first profession alpha.
    -- Selection stored on SanctumDB.ui.crafting, lazy-created; chip pool
    -- lives on craftingContent.chipPool to keep module-scope locals
    -- under Lua's 200-var ceiling (WV-D-046 / WV-D-050 / WV-D-087).
    SanctumDB.ui.crafting = SanctumDB.ui.crafting or {}
    local sel = SanctumDB.ui.crafting
    if sel.profession and not tContains(profNames, sel.profession) then
        sel.profession = nil
    end
    if not sel.profession and #profNames > 0 then
        sel.profession = profNames[1]
    end

    local chipPool   = craftingContent.chipPool
    local chipAnchor = craftingContent.chipsAnchor
    local function getChip(idx)
        local c = chipPool[idx]
        if c then return c end
        c = CreateFrame("Button", nil, chipAnchor)
        c:SetHeight(22)
        c.bg = c:CreateTexture(nil, "BACKGROUND")
        c.bg:SetAllPoints(c)
        c.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)
        c.label = c:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        c.label:SetPoint("CENTER", c, "CENTER", 0, 0)
        c:SetScript("OnEnter", function(self) self.bg:SetColorTexture(0.15, 0.20, 0.30, 0.7) end)
        c:SetScript("OnLeave", function(self)
            if self.isActive then self.bg:SetColorTexture(0.20, 0.30, 0.45, 0.85)
            else                  self.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6) end
        end)
        chipPool[idx] = c
        return c
    end

    -- v0.5.4 / WV-D-090: single-line LEFT-anchored chip row inside a
    -- horizontal ScrollFrame (chipsScroll), with the visible slider under
    -- it. Same UX Upgrades tab has used since WV-D-041 / WV-D-042 --
    -- operator preferred it over v0.5.3's wrap-to-two-rows layout. Chip
    -- anchor sized to max(chipX, viewport) so the scroll range is correct;
    -- if everything fits, range is 0 and the slider is hidden.
    local chipsScroll = craftingContent.chipsScroll
    local chipsSlider = craftingContent.chipsSlider
    local chipsThumb  = craftingContent.chipsThumb
    for _, c in ipairs(chipPool) do c:Hide() end
    local chipX = 0
    for i, name in ipairs(profNames) do
        local chip = getChip(i)
        chip.label:SetText(name)
        chip:SetWidth(math.max(70, chip.label:GetStringWidth() + 16))
        chip:ClearAllPoints()
        chip:SetPoint("LEFT", chipAnchor, "LEFT", chipX, 0)
        chip.isActive = (name == sel.profession)
        if chip.isActive then
            chip.bg:SetColorTexture(0.20, 0.30, 0.45, 0.85)
            chip.label:SetTextColor(0.6, 0.83, 1.0)
        else
            chip.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)
            chip.label:SetTextColor(0.75, 0.75, 0.75)
        end
        chip:SetScript("OnClick", function()
            sel.profession = name
            if RenderCrafting then RenderCrafting() end
        end)
        chip:Show()
        chipX = chipX + chip:GetWidth() + 4
    end

    -- Size the scroll child to fit the full chip row so the horizontal
    -- scroll range is correct. If chips fit within the viewport, range=0.
    local chipsViewW = math.floor(chipsScroll:GetWidth())
    if chipsViewW < 100 then chipsViewW = FRAME_W - 24 end
    chipAnchor:SetSize(math.max(chipX, chipsViewW), 22)

    -- Clamp any stale scroll offset that overshoots the new range.
    if chipsScroll:GetHorizontalScrollRange() and
       chipsScroll:GetHorizontalScroll() > chipsScroll:GetHorizontalScrollRange() then
        chipsScroll:SetHorizontalScroll(chipsScroll:GetHorizontalScrollRange())
    end

    -- Drive the visible slider from the scroll range; auto-hide when
    -- everything fits. Thumb width proportional to visible fraction.
    local hRange = chipsScroll:GetHorizontalScrollRange() or 0
    if hRange > 0 then
        chipsSlider:SetMinMaxValues(0, hRange)
        if chipsSlider:GetValue() > hRange then chipsSlider:SetValue(hRange) end
        local viewFrac = math.max(0.1, math.min(1.0, chipsViewW / math.max(1, chipX)))
        chipsThumb:SetWidth(math.max(24, math.floor(chipsViewW * viewFrac)))
        chipsSlider:Show()
    else
        chipsSlider:Hide()
        chipsSlider:SetValue(0)
        chipsScroll:SetHorizontalScroll(0)
    end

    -- Hide every pooled visual so we can re-show only what this render uses.
    for _, h in ipairs(craftingHeaderPool)    do h:Hide() end
    for _, r in ipairs(craftingToonRowPool)   do r:Hide() end
    for _, r in ipairs(craftingRecipeRowPool) do r:Hide() end

    -- Content width = current scroll-frame width. Recomputed each render so
    -- the layout survives a future frame resize. Fall back to a computed
    -- default on the very first render (frame still hidden at ADDON_LOADED).
    local contentW = math.floor(craftingScroll:GetWidth() - 4)
    if contentW < 100 then contentW = FRAME_W - 60 end

    -- Toon summary row layout (same as v0.3.1.4): Name / Level / Rank / RecipeCount.
    local TOON_COL_NAME_W    = 120
    local TOON_COL_LEVEL_W   = 50
    local TOON_COL_RANK_W    = 70
    local TOON_COL_RECIPES_W = 100
    local TOON_COL_GAP       = 8

    -- Recipe row layout (v0.3.2): Recipe name / MinLvl / Known-toons.
    local REC_COL_RECIPE_W    = 210
    local REC_COL_MINLVL_W    = 60
    local REC_COL_GAP         = 8
    -- v0.7.5 / WV-D-114: per-toon "Name (difficulty)" cells on the Crafting
    -- recipe rows. Fixed cell width so cells align across recipes (matches
    -- Reagents-tab REAG_TOON_CELL_W pattern from WV-D-085). Sized for the
    -- longest realistic combo at GameFontHighlightSmall (10pt Friz Quadrata):
    -- "Gwenevire (optimal)" ~19 chars ≈ 110 px; 140 leaves breathing room
    -- for even longer future toon names without cells butting against each
    -- other. Was a single wrapping FontString (r.known) in v0.7.4 and prior;
    -- with 4-5 toons per recipe the wrapped text piled up unreadably.
    local REC_COL_TOON_CELL_W = 140

    local function GetCraftingHeader(idx)
        local h = craftingHeaderPool[idx]
        if not h then
            -- v0.5.5 / WV-D-091: profession header ("Alchemy (27 unique
            -- recipes across 3 toons)") uses GameFontNormalSmall (was
            -- GameFontNormal) so it matches Cooldowns' character row.
            -- Operator flagged the header + toon-summary row as too big
            -- relative to Cooldowns; this brings them to visual parity.
            h = craftingChild:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            h:SetJustifyH("LEFT")
            craftingHeaderPool[idx] = h
        end
        -- Refresh font each render so a live /reload picks up the new
        -- size on already-created pooled headers (same pattern the
        -- recipe row uses per WV-D-089).
        h:SetFontObject("GameFontNormalSmall")
        h:SetWidth(contentW)
        return h
    end

    local function GetCraftingToonRow(idx)
        local r = craftingToonRowPool[idx]
        if r then
            -- v0.5.5 / WV-D-091: refresh fonts each render for pooled
            -- rows created before the downgrade below.
            r.name:SetFontObject("GameFontHighlightSmall")
            r.rank:SetFontObject("GameFontHighlightSmall")
            r.recipes:SetFontObject("GameFontHighlightSmall")
            return r
        end

        r = CreateFrame("Frame", nil, craftingChild)
        r:SetSize(contentW - CRAFT_INDENT, CRAFT_LINE_H)

        -- v0.5.5 / WV-D-091: whole toon summary row on Small fonts to
        -- match Cooldowns' character line visual weight. name / rank /
        -- recipes were GameFontHighlight (12pt); level was already
        -- GameFontHighlightSmall (10pt) which is the target.
        r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.name:SetPoint("LEFT", r, "LEFT", 0, 0)
        r.name:SetWidth(TOON_COL_NAME_W); r.name:SetJustifyH("LEFT")

        r.level = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.level:SetPoint("LEFT", r.name, "RIGHT", TOON_COL_GAP, 0)
        r.level:SetWidth(TOON_COL_LEVEL_W); r.level:SetJustifyH("LEFT")
        r.level:SetTextColor(0.53, 0.53, 0.53)  -- grey

        r.rank = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.rank:SetPoint("LEFT", r.level, "RIGHT", 4, 0)
        r.rank:SetWidth(TOON_COL_RANK_W); r.rank:SetJustifyH("LEFT")

        r.recipes = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.recipes:SetPoint("LEFT", r.rank, "RIGHT", TOON_COL_GAP, 0)
        r.recipes:SetWidth(TOON_COL_RECIPES_W); r.recipes:SetJustifyH("LEFT")
        r.recipes:SetTextColor(0.53, 0.53, 0.53)  -- grey

        craftingToonRowPool[idx] = r
        return r
    end

    local function GetCraftingRecipeRow(idx)
        local r = craftingRecipeRowPool[idx]
        if r then
            -- Refresh known-column width each render in case contentW changed.
            local knownW = math.max(80, contentW - CRAFT_INDENT - REC_COL_RECIPE_W - REC_COL_GAP - REC_COL_MINLVL_W - REC_COL_GAP)
            r.known:SetWidth(knownW)
            -- v0.5.3 / WV-D-089: pooled rows created before the font
            -- downgrade below stay at their original larger font
            -- otherwise -- explicitly re-set each render so a live
            -- /reload picks the new size up without discarding the pool.
            r.name:SetFontObject("GameFontHighlightSmall")
            return r
        end

        -- v0.5.0 / WV-D-086: recipe row is now a Button (was Frame in
        -- v0.3.2) so it can capture hover + click for item tooltip and
        -- shift-click-to-chat. Buttons are Frames underneath, so all
        -- prior visual anchoring code continues to work unchanged.
        r = CreateFrame("Button", nil, craftingChild)
        r:SetSize(contentW - CRAFT_INDENT, CRAFT_LINE_H)
        r:RegisterForClicks("AnyUp")

        -- Hover highlight (Sanctum-blue tint at 25% alpha, matches the
        -- Upgrades-tab pattern from WV-D-049).
        r.hl = r:CreateTexture(nil, "BACKGROUND")
        r.hl:SetAllPoints(r)
        r.hl:SetColorTexture(0.30, 0.60, 1.00, 0.25)
        r.hl:Hide()

        -- TOPLEFT anchors (rather than LEFT) so that when the known-toons
        -- column wraps to multiple lines, the recipe name and minLvl stay
        -- aligned to the top of the row rather than floating at its centre.
        --
        -- v0.5.3 / WV-D-089: r.name is GameFontHighlightSmall (was
        -- GameFontHighlight in v0.5.0) so it visually matches the recipe
        -- names on the Reagents and Upgrades tabs. Operator reported the
        -- Crafting rows looked notably chunkier than the other two tabs.
        r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 0, -1)
        r.name:SetWidth(REC_COL_RECIPE_W); r.name:SetJustifyH("LEFT")

        r.minLvl = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.minLvl:SetPoint("TOPLEFT", r.name, "TOPRIGHT", REC_COL_GAP, 0)
        r.minLvl:SetWidth(REC_COL_MINLVL_W); r.minLvl:SetJustifyH("LEFT")
        r.minLvl:SetTextColor(0.53, 0.53, 0.53)  -- grey

        r.known = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.known:SetPoint("TOPLEFT", r.minLvl, "TOPRIGHT", REC_COL_GAP, 0)
        local knownW = math.max(80, contentW - CRAFT_INDENT - REC_COL_RECIPE_W - REC_COL_GAP - REC_COL_MINLVL_W - REC_COL_GAP)
        r.known:SetWidth(knownW); r.known:SetJustifyH("LEFT")
        if r.known.SetWordWrap then r.known:SetWordWrap(true) end

        -- Hover + click behavior. Recipes without an itemLink (spells,
        -- non-item recipes, older captures) stay non-interactive -- the
        -- OnEnter/OnClick handlers guard on r.itemLink and no-op.
        --
        -- v0.5.2 / WV-D-088: BOTTOMLEFT-at-cursor anchor per WV-D-052
        -- (Upgrades tab pattern) -- tooltip opens UP-and-RIGHT from the
        -- pointer, so it doesn't cover the recipe list below the hovered
        -- row. ANCHOR_CURSOR (default) puts the tooltip's TOPLEFT at the
        -- cursor and extends DOWN, hiding the rows the operator is
        -- scanning. Same manual SetPoint escape hatch as WV-D-052.
        r:SetScript("OnEnter", function(self)
            if self.itemLink and GameTooltip and GameTooltip.SetOwner then
                self.hl:Show()
                GameTooltip:SetOwner(self, "ANCHOR_NONE")
                GameTooltip:ClearAllPoints()
                local cx, cy = GetCursorPosition()
                local scale  = (UIParent and UIParent.GetEffectiveScale
                                and UIParent:GetEffectiveScale()) or 1
                GameTooltip:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT",
                                     cx / scale + 4, cy / scale + 4)
                if GameTooltip.SetHyperlink then
                    GameTooltip:SetHyperlink(self.itemLink)
                end
                GameTooltip:Show()
            end
        end)
        r:SetScript("OnLeave", function(self)
            self.hl:Hide()
            if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(self) then
                GameTooltip:Hide()
            end
        end)
        r:SetScript("OnClick", function(self, button)
            if self.itemLink and HandleModifiedItemClick then  -- WV-B-001
                HandleModifiedItemClick(self.itemLink)
            end
        end)

        craftingRecipeRowPool[idx] = r
        return r
    end

    local headerIdx   = 0
    local toonRowIdx  = 0
    local recRowIdx   = 0
    local yOffset     = -2  -- small top padding inside the scroll child

    -- v0.5.0 / WV-D-086: renders ONLY the selected profession's block.
    -- Empty-state (no professions captured at all) handled at the tail.
    if sel.profession and byProfession[sel.profession] then
        local profName = sel.profession
        local bp = byProfession[profName]

        -- Gather recipe names and sort alphabetically.
        local recipeNames = {}
        for rn in pairs(bp.recipes) do table.insert(recipeNames, rn) end
        table.sort(recipeNames)

        -- Sort toons by highest rank first (matches v0.3.1.4 behavior).
        table.sort(bp.chars, function(a, b)
            if a.rank ~= b.rank then return a.rank > b.rank end
            return (a.charName or "") < (b.charName or "")
        end)

        -- Count characters who have opened this profession's window (i.e.,
        -- have a captured recipe list).
        local capturedChars = 0
        for _, c in ipairs(bp.chars) do
            if c.hasRecipes then capturedChars = capturedChars + 1 end
        end

        -- Profession header (Sanctum blue) with unique-recipe count.
        headerIdx = headerIdx + 1
        local h = GetCraftingHeader(headerIdx)
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", craftingChild, "TOPLEFT", 0, yOffset)
        local suffix
        if #recipeNames > 0 then
            suffix = string.format("  |cff888888(%d unique recipe%s across %d toon%s)|r",
                #recipeNames, #recipeNames == 1 and "" or "s",
                capturedChars, capturedChars == 1 and "" or "s")
        else
            suffix = "  |cff888888(no recipes captured yet -- open profession window on each toon)|r"
        end
        h:SetText(string.format("|cff9cd3ff%s|r%s", profName, suffix))
        h:Show()
        yOffset = yOffset - CRAFT_LINE_H

        -- Toon summary block: one row per character who has this profession.
        for _, c in ipairs(bp.chars) do
            toonRowIdx = toonRowIdx + 1
            local tr = GetCraftingToonRow(toonRowIdx)
            tr:ClearAllPoints()
            tr:SetPoint("TOPLEFT", craftingChild, "TOPLEFT", CRAFT_INDENT, yOffset)

            local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.class]
            local cstr  = (color and color.colorStr) or "ffffffff"
            tr.name:SetText(string.format("|c%s%s|r", cstr, c.charName))
            tr.level:SetText(string.format("lvl %d", c.level))
            tr.rank:SetText(string.format("%d/%d", c.rank, c.maxRank))
            local perToon = 0
            for _, agg in pairs(bp.recipes) do
                for _, entry in ipairs(agg.known) do
                    if entry.charName == c.charName then perToon = perToon + 1 end
                end
            end
            tr.recipes:SetText(c.hasRecipes and (perToon .. " recipes") or "")
            tr:Show()
            yOffset = yOffset - CRAFT_LINE_H
        end

        -- Small visual gap between the toon summary block and the recipe list.
        if #bp.chars > 0 and #recipeNames > 0 then
            yOffset = yOffset - CRAFT_GAP
        end

        -- Recipe list: one row per unique recipe, deduped across toons.
        for _, recipeName in ipairs(recipeNames) do
            local agg = bp.recipes[recipeName]

            -- Sort the known-toons list alphabetically for stable output.
            table.sort(agg.known, function(a, b)
                if a.charName == b.charName then return false end
                return (a.charName or "") < (b.charName or "")
            end)

            recRowIdx = recRowIdx + 1
            local r = GetCraftingRecipeRow(recRowIdx)
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", craftingChild, "TOPLEFT", CRAFT_INDENT, yOffset)

            -- v0.5.3 / WV-D-089: colour the recipe name by item quality
            -- so Common / Uncommon / Rare / Epic reads at a glance
            -- (matches how Blizzard tints item text in chat / tooltips).
            -- The captured itemLink already carries Blizzard's quality
            -- colour in its "|cAARRGGBB..." prefix -- extract and reuse
            -- that rather than looking the item up again via GetItemInfo
            -- (which would race the addon on cold cache). Recipes without
            -- an itemLink (spells, older captures) stay uncoloured -- the
            -- default white matches how they rendered in v0.5.2.
            local nameStr = recipeName
            if agg.itemLink then
                local qc = agg.itemLink:match("^|c(%x%x%x%x%x%x%x%x)")
                if qc then
                    nameStr = "|c" .. qc .. recipeName .. "|r"
                end
            end
            r.name:SetText(nameStr)
            r.minLvl:SetText(agg.requiredLevel
                and string.format("lvl %d", agg.requiredLevel)
                or  "lvl --")

            -- v0.5.0 / WV-D-086: attach itemLink so the row's OnEnter can
            -- render a Blizzard item tooltip on hover, and OnClick can
            -- shift-click-into-chat. Nil for spells / non-item recipes;
            -- handlers guard on the field and no-op cleanly.
            r.itemLink = agg.itemLink
            r.hl:Hide()

            -- v0.7.5 / WV-D-114: per-toon cells rendered as a fixed grid
            -- (matches Reagents' per-toon column layout from WV-D-085)
            -- instead of the wrapping single-FontString stream used through
            -- v0.7.4. The old wrap looked jumbled once a recipe had 4-5
            -- known toons because word-wrap broke between "Name" and
            -- "(diff)" and the columns didn't align between recipe rows.
            --
            -- Layout: cells start at (REC_COL_RECIPE_W + REC_COL_GAP +
            -- REC_COL_MINLVL_W + REC_COL_GAP) relative to the row's LEFT,
            -- flow left-to-right for cellsPerRow cells, then wrap down
            -- CRAFT_LINE_H. Row height = ceil(knownCount / cellsPerRow) *
            -- CRAFT_LINE_H so a 5-toon recipe with 3 cells/row occupies 2
            -- line-heights, and a 1-toon recipe stays 1 line tall.
            --
            -- The button (r) still spans the full row height, so hover
            -- tooltip and shift-click into chat continue to work over the
            -- whole area including the toon-cell columns. Cells are
            -- FontStrings on OVERLAY (no EnableMouse) so they don't
            -- intercept clicks.
            r.known:Hide()  -- retired; kept in pool but never re-shown
            r.cells = r.cells or {}
            for _, c in ipairs(r.cells) do c:Hide() end

            local knownX     = REC_COL_RECIPE_W + REC_COL_GAP
                             + REC_COL_MINLVL_W + REC_COL_GAP
            local knownAvailW = (contentW - CRAFT_INDENT) - knownX
            local cellsPerRow = math.max(1,
                math.floor(knownAvailW / REC_COL_TOON_CELL_W))

            local col, gridRow = 0, 0
            for i, entry in ipairs(agg.known) do
                local classColor = RAID_CLASS_COLORS and RAID_CLASS_COLORS[entry.class]
                local ccstr      = (classColor and classColor.colorStr) or "ffffffff"
                local dcstr      = DIFFICULTY_COLORS[entry.difficulty] or "ffffffff"

                local fs = r.cells[i]
                if not fs then
                    fs = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                    fs:SetJustifyH("LEFT")
                    if fs.SetWordWrap then fs:SetWordWrap(false) end
                    r.cells[i] = fs
                end
                fs:SetWidth(REC_COL_TOON_CELL_W)
                fs:ClearAllPoints()
                fs:SetPoint("TOPLEFT", r, "TOPLEFT",
                            knownX + col * REC_COL_TOON_CELL_W,
                            -1 - gridRow * CRAFT_LINE_H)
                fs:SetText(string.format("|c%s%s|r |c%s(%s)|r",
                                         ccstr, entry.charName,
                                         dcstr, entry.difficulty))
                fs:Show()

                col = col + 1
                if col >= cellsPerRow then
                    col     = 0
                    gridRow = gridRow + 1
                end
            end
            r:Show()

            -- Every recipe in this list has at least one known toon (that's
            -- how it got here), so #agg.known >= 1 -- max(1, ...) is belt-
            -- and-suspenders for the empty case.
            local rowsUsed = math.max(1, math.ceil(#agg.known / cellsPerRow))
            local rowH     = rowsUsed * CRAFT_LINE_H
            r:SetHeight(rowH)
            yOffset = yOffset - rowH
        end
    end

    if #profNames == 0 then
        headerIdx = headerIdx + 1
        local h = GetCraftingHeader(headerIdx)
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", craftingChild, "TOPLEFT", 0, -2)
        h:SetText("|cff888888No professions captured yet. Log in on each character to trigger capture.|r")
        h:Show()
        yOffset = -2 - CRAFT_LINE_H
    end

    -- Size the scroll child + update slider range in one shared helper.
    UpdateScrollSlider(craftingScroll, craftingChild, craftingSlider,
                       contentW, -yOffset + 2)
end

-- ---------------------------------------------------------------------------
-- Reagents tab content (v0.3.2.2)
--   Pick a profession + a recipe, see the reagent list with per-toon bag
--   counts, and a can-craft-now summary. Answers "which of my toons has
--   the mats for this?" -- second half of WV-D-020's v0.3.2 slice.
-- ---------------------------------------------------------------------------

local reagHeader = reagentsContent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
reagHeader:SetPoint("TOPLEFT", reagentsContent, "TOPLEFT", 0, 0)
reagHeader:SetText("|cff9cd3ffReagent check|r")

local reagHint = reagentsContent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
reagHint:SetPoint("TOPLEFT",  reagentsContent, "TOPLEFT",  0, -20)
reagHint:SetPoint("TOPRIGHT", reagentsContent, "TOPRIGHT", -16, -20)
reagHint:SetJustifyH("LEFT")
reagHint:SetText("Pick a profession, then a recipe. Per-toon reagent counts come from bags + bank + mail captured at each character's last login (WV-D-085).")

-- Profession chip row -- a horizontal band of clickable buttons, one per
-- profession that has at least one captured recipe.
--
-- v0.5.4 / WV-D-090: horizontal ScrollFrame + slider (matches Upgrades
-- WV-D-041 / WV-D-042 machinery; replaces v0.5.3's wrap-to-two-rows).
-- Scroll wrapper + slider live as fields on `reagentsContent` (existing
-- module frame) so no new module-scope locals are introduced (WV-D-050).
-- `reagChipsAnchor` stays a module-scope local because it already was
-- one (net: 0 new module-scope locals).
reagentsContent.chipsScroll = CreateFrame("ScrollFrame", nil, reagentsContent)
reagentsContent.chipsScroll:SetPoint("TOPLEFT",  reagentsContent, "TOPLEFT",  0, -46)
reagentsContent.chipsScroll:SetPoint("TOPRIGHT", reagentsContent, "TOPRIGHT", 0, -46)
reagentsContent.chipsScroll:SetHeight(22)
reagentsContent.chipsScroll:EnableMouseWheel(true)

local reagChipsAnchor = CreateFrame("Frame", nil, reagentsContent.chipsScroll)
reagChipsAnchor:SetSize(1, 22)   -- resized in RenderReagents
reagentsContent.chipsScroll:SetScrollChild(reagChipsAnchor)

reagentsContent.chipsSlider = CreateFrame("Slider", nil, reagentsContent)
reagentsContent.chipsSlider:SetPoint("TOPLEFT",  reagentsContent.chipsScroll, "BOTTOMLEFT",  0, -SCROLL_SLIDER_GAP)
reagentsContent.chipsSlider:SetPoint("TOPRIGHT", reagentsContent.chipsScroll, "BOTTOMRIGHT", 0, -SCROLL_SLIDER_GAP)
reagentsContent.chipsSlider:SetHeight(SCROLL_SLIDER_W)
reagentsContent.chipsSlider:SetOrientation("HORIZONTAL")
reagentsContent.chipsSlider:SetMinMaxValues(0, 0)
reagentsContent.chipsSlider:SetValueStep(1)
if reagentsContent.chipsSlider.SetObeyStepOnDrag then reagentsContent.chipsSlider:SetObeyStepOnDrag(true) end
reagentsContent.chipsSlider:SetValue(0)

reagentsContent.chipsSliderBG = reagentsContent.chipsSlider:CreateTexture(nil, "BACKGROUND")
reagentsContent.chipsSliderBG:SetAllPoints(reagentsContent.chipsSlider)
reagentsContent.chipsSliderBG:SetColorTexture(0.10, 0.10, 0.15, 0.55)

reagentsContent.chipsThumb = reagentsContent.chipsSlider:CreateTexture(nil, "ARTWORK")
reagentsContent.chipsThumb:SetTexture("Interface\\Buttons\\WHITE8X8")
reagentsContent.chipsThumb:SetSize(40, SCROLL_SLIDER_W)
reagentsContent.chipsThumb:SetVertexColor(0.30, 0.45, 0.60, 0.9)
reagentsContent.chipsSlider:SetThumbTexture(reagentsContent.chipsThumb)
reagentsContent.chipsSlider:Hide()

reagentsContent.chipsSlider:SetScript("OnValueChanged", function(self, value)
    reagentsContent.chipsScroll:SetHorizontalScroll(value)
end)

reagentsContent.chipsScroll:SetScript("OnMouseWheel", function(_, delta)
    local range = reagentsContent.chipsScroll:GetHorizontalScrollRange() or 0
    if range <= 0 then return end
    local cur   = reagentsContent.chipsScroll:GetHorizontalScroll() or 0
    local step  = 80
    local newV  = cur - delta * step
    if newV < 0     then newV = 0     end
    if newV > range then newV = range end
    reagentsContent.chipsScroll:SetHorizontalScroll(newV)
    if reagentsContent.chipsSlider:IsShown() then reagentsContent.chipsSlider:SetValue(newV) end
end)

local reagChipPool = {}

-- Recipe list scroll -- shows recipes for the selected profession, one per row.
-- Roughly 5 rows visible; scrolls when the profession has more.
-- v0.5.4 / WV-D-090: bumped -78 → -92 to leave room for the horizontal
-- chip slider under the chip row (chip 22 + gap 4 + slider 12 + trailing
-- gap 8 = 46 px below the -46 chip anchor top).
local REAG_LIST_H = 100
local reagListScroll, reagListChild, reagListSlider = MakeScrollArea(reagentsContent)
reagListScroll:SetPoint("TOPLEFT",  reagentsContent, "TOPLEFT",  0, -92)
reagListScroll:SetPoint("TOPRIGHT", reagentsContent, "TOPRIGHT", -SCROLL_RESERVE, -92)
reagListScroll:SetHeight(REAG_LIST_H)

local reagListRowPool = {}

-- Detail panel -- shows the selected recipe's reagent list, per-toon bag
-- counts, and can-craft-now summary. Scrollable in case of many reagents
-- and many characters.
local reagDetailScroll, reagDetailChild, reagDetailSlider = MakeScrollArea(reagentsContent)
reagDetailScroll:SetPoint("TOPLEFT",     reagentsContent, "TOPLEFT",     0, -92 - REAG_LIST_H - 12)
reagDetailScroll:SetPoint("BOTTOMRIGHT", reagentsContent, "BOTTOMRIGHT", -SCROLL_RESERVE, 0)

local reagDetailFsPool = {}   -- FontString pool for detail lines

-- Selection state -- persisted to SanctumDB.ui.reagents so tab-switching
-- doesn't lose your selection between sessions.
local function GetReagSelection()
    SanctumDB.ui = SanctumDB.ui or {}
    SanctumDB.ui.reagents = SanctumDB.ui.reagents or {}
    return SanctumDB.ui.reagents
end

-- v0.4.3.8: collect professions to show as chips in the Reagents tab.
-- Was previously "professions with at least one captured recipe" -- that
-- silently hid professions the operator has on some toon but hasn't yet
-- opened the tradeskill window for. Operator surfaced this when their
-- Shaman had Alchemy but the chip was missing (no Alchemy recipes captured
-- yet on any toon). Now: show a chip for every recipe-bearing profession
-- ANY toon has, whether recipes have been captured yet or not. Empty
-- states in the recipe list + detail panel point at which toon to open
-- the window on. Gathering professions (Fishing, Herbalism, Mining,
-- Skinning) still excluded via NO_RECIPE_PROFESSIONS -- they don't have a
-- recipe list worth showing.
local function CollectProfessionsWithRecipes()
    local set = {}
    for _, ch in pairs(SanctumDB.characters or {}) do
      if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106
        for _, p in ipairs(ch.professions or {}) do
            if p.name and not NO_RECIPE_PROFESSIONS[p.name] then
                set[p.name] = true
            end
        end
      end
    end
    local out = {}
    for name in pairs(set) do table.insert(out, name) end
    table.sort(out)
    return out
end

-- Collect the deduped recipe list for a profession + a lookup from recipe
-- name to the first captured entry (used to pull reagents / requiredLevel).
-- Reagent lists are the same across characters for a given recipe, so any
-- captured entry serves as the reagent source; we prefer one that HAS a
-- reagents array (older captures from v0.3.1 don't).
local function CollectRecipesForProfession(profName)
    local seen = {}
    local ordered = {}
    for _, ch in pairs(SanctumDB.characters or {}) do
      if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106
        for _, p in ipairs(ch.professions or {}) do
            if p.name == profName and p.recipes then
                for _, rec in ipairs(p.recipes) do
                    if rec.name then
                        local prior = seen[rec.name]
                        if not prior then
                            seen[rec.name] = rec
                            table.insert(ordered, rec.name)
                        elseif not prior.reagents and rec.reagents then
                            -- Prefer the entry that has captured reagents.
                            seen[rec.name] = rec
                        end
                    end
                end
            end
        end
      end  -- v0.7.0 / WV-D-106: end faction-filter gate
    end
    table.sort(ordered)
    return ordered, seen
end

-- For each character, sum the count of an itemID across all bags.
-- Returns { { charName, class, count }, ... } sorted by count desc, then name.
local function CountReagentAcrossToons(itemID, itemName)
    -- WV-D-085: bug fix -- previously counted only ch.bags, so a
    -- reagent sitting in the operator's bank or in a mail attachment
    -- rendered as 0 in the per-toon reagent column even though the
    -- toon actually had the item on hand. Now walks all three
    -- inventories: bag bags (bag ID -> item list), bank bags (same
    -- shape, in ch.bank per WV-D-034), and mail attachments (in
    -- ch.mail per WV-D-036, with items nested under msg.attachments).
    local function _matches(item)
        if not item then return false end
        if itemID and item.itemID == itemID then return true end
        if not itemID and itemName and item.name == itemName then return true end
        return false
    end
    local out = {}
    for _, ch in pairs(SanctumDB.characters or {}) do
      if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106
        local total = 0
        -- Bags
        if ch.bags then
            for _, bag in pairs(ch.bags) do
                for _, item in ipairs(bag) do
                    if _matches(item) then total = total + (item.count or 1) end
                end
            end
        end
        -- Bank (same shape as bags -- bag ID -> item list, per WV-D-034)
        if ch.bank then
            for _, bag in pairs(ch.bank) do
                for _, item in ipairs(bag) do
                    if _matches(item) then total = total + (item.count or 1) end
                end
            end
        end
        -- Mail (list of messages, each with an attachments array; per
        -- WV-D-036). Attachment shape mirrors an item row.
        if ch.mail then
            for _, msg in ipairs(ch.mail) do
                for _, a in ipairs(msg.attachments or {}) do
                    if _matches(a) then total = total + (a.count or 1) end
                end
            end
        end
        table.insert(out, {
            charName = ch.name or "?",
            class    = ch.class,
            count    = total,
        })
      end
    end
    table.sort(out, function(a, b)
        if a.count ~= b.count then return a.count > b.count end
        return (a.charName or "") < (b.charName or "")
    end)
    return out
end

-- Get a chip button from the pool, or create one.
local function GetReagChip(idx)
    local c = reagChipPool[idx]
    if c then return c end
    c = CreateFrame("Button", nil, reagChipsAnchor)
    c:SetHeight(22)
    c.bg = c:CreateTexture(nil, "BACKGROUND")
    c.bg:SetAllPoints(c)
    c.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)
    c.label = c:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    c.label:SetPoint("CENTER", c, "CENTER", 0, 0)
    c:SetScript("OnEnter", function(self) self.bg:SetColorTexture(0.15, 0.20, 0.30, 0.7) end)
    c:SetScript("OnLeave", function(self)
        if self.isActive then self.bg:SetColorTexture(0.20, 0.30, 0.45, 0.85)
        else                  self.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6) end
    end)
    reagChipPool[idx] = c
    return c
end

-- Recipe list row (button, clickable).
--
-- v0.5.7 / WV-D-093: OnEnter also shows a Blizzard item tooltip when the
-- row's captured `itemLink` is available, using the same WV-D-052 /
-- WV-D-088 BOTTOMLEFT-at-cursor anchor the Crafting tab uses (opens
-- up-and-right so the recipe list below stays visible). OnClick handles
-- shift-click-into-chat via HandleModifiedItemClick. Recipes without an
-- itemLink (spells, older captures) stay non-interactive on hover -- the
-- handlers guard on `self.itemLink` and no-op cleanly.
local function GetReagListRow(idx)
    local r = reagListRowPool[idx]
    if r then return r end
    r = CreateFrame("Button", nil, reagListChild)
    r:SetHeight(16)
    r:RegisterForClicks("AnyUp")
    r.label = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.label:SetPoint("LEFT",  r, "LEFT",  4, 0)
    r.label:SetPoint("RIGHT", r, "RIGHT", -4, 0)
    r.label:SetJustifyH("LEFT")
    r.hl = r:CreateTexture(nil, "BACKGROUND")
    r.hl:SetAllPoints(r)
    r.hl:SetColorTexture(0.20, 0.30, 0.45, 0)  -- transparent by default
    r:SetScript("OnEnter", function(self)
        if not self.isActive then self.hl:SetColorTexture(0.12, 0.18, 0.28, 0.55) end
        -- v0.5.7 / WV-D-093: item tooltip on hover, WV-D-052 anchor
        -- pattern (BOTTOMLEFT at cursor, opens up-and-right).
        if self.itemLink and GameTooltip and GameTooltip.SetOwner then
            GameTooltip:SetOwner(self, "ANCHOR_NONE")
            GameTooltip:ClearAllPoints()
            local cx, cy = GetCursorPosition()
            local scale  = (UIParent and UIParent.GetEffectiveScale
                            and UIParent:GetEffectiveScale()) or 1
            GameTooltip:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT",
                                 cx / scale + 4, cy / scale + 4)
            if GameTooltip.SetHyperlink then
                GameTooltip:SetHyperlink(self.itemLink)
            end
            GameTooltip:Show()
        end
    end)
    r:SetScript("OnLeave", function(self)
        if self.isActive then self.hl:SetColorTexture(0.20, 0.30, 0.45, 0.75)
        else                  self.hl:SetColorTexture(0, 0, 0, 0) end
        if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(self) then
            GameTooltip:Hide()
        end
    end)
    reagListRowPool[idx] = r
    return r
end

-- Detail-panel FontString from the pool. Two flavours share the same pool:
-- (a) wrapped "line" FontStrings for narrative rows (recipe header,
--     Known by / Can-craft / Cannot-craft summaries),
-- (b) unwrapped "cell" FontStrings for the reagent grid (v0.4.3.6) --
--     reagent name, need count, per-toon count columns.
-- The two share the pool because a FontString's SetWordWrap can be flipped
-- per render; keeping one pool avoids doubling the FontString count.
local function GetReagDetailFs(idx)
    local fs = reagDetailFsPool[idx]
    if fs then return fs end
    fs = reagDetailChild:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetJustifyH("LEFT")
    if fs.SetWordWrap then fs:SetWordWrap(true) end
    reagDetailFsPool[idx] = fs
    return fs
end

-- Forward-declared above.
RenderReagents = function()
    -- v0.4.3.7: reagent grid column widths. WERE module-scope locals in
    -- v0.4.3.6 and pushed the main chunk over Lua 5.1's 200-local limit,
    -- breaking the addon load ("main function has more than 200 local
    -- variables"). Moved INSIDE RenderReagents where they're the only
    -- caller. General rule: any local that isn't shared across functions
    -- belongs inside the function that uses it, not at module scope.
    -- Sized empirically against operator's own toon-name lengths (up to
    -- "Trïshïa 12" ~60 px at the small font); 88 px cell width leaves
    -- comfortable padding.
    local REAG_NAME_COL_W  = 132
    local REAG_NEED_COL_W  = 60
    local REAG_TOON_CELL_W = 88
    local REAG_ROW_H       = 14

    -- Content width for the two scroll children.
    local listW   = math.floor(reagListScroll:GetWidth()   - 4)
    local detailW = math.floor(reagDetailScroll:GetWidth() - 4)
    if listW   < 100 then listW   = FRAME_W - 60 end
    if detailW < 100 then detailW = FRAME_W - 60 end

    local sel = GetReagSelection()
    local profs = CollectProfessionsWithRecipes()

    -- If the persisted profession no longer has recipes (e.g., data cleared),
    -- fall back to the first available.
    if sel.profession and not tContains(profs, sel.profession) then
        sel.profession = nil
    end
    if not sel.profession and #profs > 0 then
        sel.profession = profs[1]
        sel.recipe     = nil
    end

    -- ---- Render profession chips ----
    -- v0.5.4 / WV-D-090: single-line LEFT-anchored chip row inside the
    -- horizontal ScrollFrame + slider (same UX Upgrades has used since
    -- WV-D-041 / WV-D-042; replaces v0.5.3's wrap layout). Chip anchor
    -- sized to max(chipX, viewport) so the scroll range is correct.
    local chipsScroll = reagentsContent.chipsScroll
    local chipsSlider = reagentsContent.chipsSlider
    local chipsThumb  = reagentsContent.chipsThumb
    for _, c in ipairs(reagChipPool) do c:Hide() end
    local chipX = 0
    for i, name in ipairs(profs) do
        local chip = GetReagChip(i)
        chip.label:SetText(name)
        chip:SetWidth(math.max(70, chip.label:GetStringWidth() + 16))
        chip:ClearAllPoints()
        chip:SetPoint("LEFT", reagChipsAnchor, "LEFT", chipX, 0)
        chip.isActive = (name == sel.profession)
        if chip.isActive then
            chip.bg:SetColorTexture(0.20, 0.30, 0.45, 0.85)
            chip.label:SetTextColor(0.6, 0.83, 1.0)
        else
            chip.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)
            chip.label:SetTextColor(0.75, 0.75, 0.75)
        end
        chip:SetScript("OnClick", function()
            sel.profession = name
            sel.recipe     = nil
            if RenderReagents then RenderReagents() end
        end)
        chip:Show()
        chipX = chipX + chip:GetWidth() + 4
    end

    -- Size the scroll child + drive the visible slider (same shape as
    -- Upgrades and Crafting; auto-hide when everything fits).
    local chipsViewW = math.floor(chipsScroll:GetWidth())
    if chipsViewW < 100 then chipsViewW = FRAME_W - 24 end
    reagChipsAnchor:SetSize(math.max(chipX, chipsViewW), 22)
    if chipsScroll:GetHorizontalScrollRange() and
       chipsScroll:GetHorizontalScroll() > chipsScroll:GetHorizontalScrollRange() then
        chipsScroll:SetHorizontalScroll(chipsScroll:GetHorizontalScrollRange())
    end
    local hRange = chipsScroll:GetHorizontalScrollRange() or 0
    if hRange > 0 then
        chipsSlider:SetMinMaxValues(0, hRange)
        if chipsSlider:GetValue() > hRange then chipsSlider:SetValue(hRange) end
        local viewFrac = math.max(0.1, math.min(1.0, chipsViewW / math.max(1, chipX)))
        chipsThumb:SetWidth(math.max(24, math.floor(chipsViewW * viewFrac)))
        chipsSlider:Show()
    else
        chipsSlider:Hide()
        chipsSlider:SetValue(0)
        chipsScroll:SetHorizontalScroll(0)
    end

    -- ---- Render recipe list for selected profession ----
    for _, r in ipairs(reagListRowPool) do r:Hide() end
    local recipesOrdered, recipesByName = {}, {}
    if sel.profession then
        recipesOrdered, recipesByName = CollectRecipesForProfession(sel.profession)
    end
    for i, rn in ipairs(recipesOrdered) do
        local r = GetReagListRow(i)
        r:SetWidth(listW)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", reagListChild, "TOPLEFT", 0, -(i - 1) * 16)

        -- v0.5.7 / WV-D-093: color the recipe name by item quality
        -- (same pattern the Crafting tab uses per WV-D-089 -- extract
        -- Blizzard's `|c<AARRGGBB>` prefix from the captured itemLink
        -- and re-apply). Recipes without an itemLink (spells, older
        -- captures) stay uncoloured white. Wrap done via SetText rather
        -- than SetTextColor so the color follows the underlying quality
        -- rather than a fixed choice.
        local rec = recipesByName[rn]
        r.itemLink = rec and rec.itemLink or nil
        local nameStr = rn
        if r.itemLink then
            local qc = r.itemLink:match("^|c(%x%x%x%x%x%x%x%x)")
            if qc then
                nameStr = "|c" .. qc .. rn .. "|r"
            end
        end
        r.label:SetText(nameStr)

        r.isActive = (rn == sel.recipe)
        if r.isActive then
            -- Selection cue is the blue background (same as before);
            -- text color is left at Blizzard's default so the |c prefix
            -- from the quality-colored SetText above still shows through.
            r.hl:SetColorTexture(0.20, 0.30, 0.45, 0.75)
            r.label:SetTextColor(1.0, 1.0, 1.0)
        else
            r.hl:SetColorTexture(0, 0, 0, 0)
            r.label:SetTextColor(1.0, 1.0, 1.0)
        end

        r:SetScript("OnClick", function(self, button)
            -- Shift-click links the item into chat (WV-D-093 parity
            -- with Crafting tab's WV-D-086 behavior); regular click
            -- selects the recipe and re-renders the detail panel.
            if IsShiftKeyDown and IsShiftKeyDown()
               and self.itemLink and HandleModifiedItemClick then
                HandleModifiedItemClick(self.itemLink)
                return
            end
            sel.recipe = rn
            if RenderReagents then RenderReagents() end
        end)
        r:Show()
    end
    UpdateScrollSlider(reagListScroll, reagListChild, reagListSlider,
                       listW, math.max(REAG_LIST_H, #recipesOrdered * 16))

    -- ---- Render detail panel for selected recipe ----
    for _, fs in ipairs(reagDetailFsPool) do fs:Hide() end
    local dIdx = 0
    local dY   = -2

    local function addLine(text, height)
        dIdx = dIdx + 1
        local fs = GetReagDetailFs(dIdx)
        if fs.SetWordWrap then fs:SetWordWrap(true) end   -- v0.4.3.6: line mode wraps
        fs:SetWidth(detailW - 4)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", reagDetailChild, "TOPLEFT", 0, dY)
        fs:SetText(text or "")
        fs:Show()
        local h = height or math.max(14, math.ceil(fs:GetStringHeight() or 14))
        dY = dY - h
    end

    -- v0.4.3.6: place a single grid cell at absolute (x, y) inside the
    -- detail child. Used for reagent name, "need N", per-toon count columns,
    -- and the "(total N)" trailing chip. Cell width is fixed; text does NOT
    -- wrap (a too-long class name simply clips at the cell edge -- rare, and
    -- the alternative of shrinking the whole grid harms readability).
    local function addCell(text, x, y, width)
        dIdx = dIdx + 1
        local fs = GetReagDetailFs(dIdx)
        if fs.SetWordWrap then fs:SetWordWrap(false) end
        fs:SetWidth(width)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", reagDetailChild, "TOPLEFT", x, y)
        fs:SetText(text or "")
        fs:Show()
    end

    -- v0.4.3.8: when the selected profession has no captured recipes on any
    -- toon, surface an actionable empty state naming the toons that have the
    -- profession skill. Previously showed the generic "select a recipe" line
    -- and the operator had no way to know why the recipe list was empty.
    if sel.profession and #recipesOrdered == 0 then
        local skilled = {}
        for _, ch in pairs(SanctumDB.characters or {}) do
          if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106
            for _, p in ipairs(ch.professions or {}) do
                if p.name == sel.profession then
                    local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[ch.class]
                    local ccstr = (color and color.colorStr) or "ffffffff"
                    table.insert(skilled, string.format("|c%s%s|r", ccstr, ch.name or "?"))
                end
            end
          end
        end
        addLine("|cffaaaaaaNo recipes captured yet for |cff9cd3ff" .. sel.profession .. "|r|cffaaaaaa.|r")
        if #skilled > 0 then
            addLine("|cff888888Open the profession window on:|r  " .. table.concat(skilled, ", "))
        else
            addLine("|cff888888(no toon has this profession skilled up yet)|r")
        end
    elseif not sel.recipe or not recipesByName[sel.recipe] then
        addLine("|cff888888Select a recipe on the left to see its reagents.|r")
    else
        local rec = recipesByName[sel.recipe]

        -- Line 1: recipe name + required character level.
        local minLvlStr = rec.requiredLevel
            and string.format("  (requires character lvl %d)", rec.requiredLevel)
             or "  (requires character lvl --)"
        addLine(string.format("|cff9cd3ff%s|r|cff888888%s|r", sel.recipe, minLvlStr))

        -- Line 2: which toons know this recipe, per-toon difficulty color.
        local knownParts = {}
        for _, ch in pairs(SanctumDB.characters or {}) do
          if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106
            for _, p in ipairs(ch.professions or {}) do
                if p.name == sel.profession and p.recipes then
                    for _, r in ipairs(p.recipes) do
                        if r.name == sel.recipe then
                            local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[ch.class]
                            local ccstr = (color and color.colorStr) or "ffffffff"
                            local dcstr = DIFFICULTY_COLORS[r.difficulty or "medium"] or "ffffffff"
                            table.insert(knownParts, string.format(
                                "|c%s%s|r |c%s(%s)|r",
                                ccstr, ch.name or "?",
                                dcstr, r.difficulty or "medium"
                            ))
                        end
                    end
                end
            end
          end
        end
        addLine("|cffaaaaaaKnown by:|r  " .. (
            #knownParts > 0 and table.concat(knownParts, "  ") or "|cff888888(nobody)|r"
        ))

        dY = dY - 6  -- small gap
        addLine("|cffaaaaaaReagents:|r")

        if not rec.reagents or #rec.reagents == 0 then
            addLine("  |cff888888(no reagents captured -- re-open the profession window on this toon)|r")
        else
            -- Roster of all characters so we can also flag "has mats but doesn't know recipe".
            local allChars = {}
            for _, ch in pairs(SanctumDB.characters or {}) do
              if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106
                table.insert(allChars, {
                    charName = ch.name or "?",
                    class    = ch.class,
                })
              end
            end
            -- Fresh scan for "who knows this recipe" -- knownParts above is
            -- already-formatted text, not a data structure we can query.
            local knownSet = {}
            for _, ch in pairs(SanctumDB.characters or {}) do
              if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106
                for _, p in ipairs(ch.professions or {}) do
                    if p.name == sel.profession and p.recipes then
                        for _, r in ipairs(p.recipes) do
                            if r.name == sel.recipe then knownSet[ch.name or "?"] = true end
                        end
                    end
                end
              end  -- v0.7.0 / WV-D-106: end faction-filter gate
            end

            -- Cross-check inventory: per-toon has-count for each reagent.
            -- Also build the per-toon "shortfalls" map to compute can-craft.
            -- v0.4.3.6: rendered as a grid rather than a wrapping single-line
            -- FontString -- with 10+ toons per reagent the flowing text wrapped
            -- awkwardly at word boundaries and per-toon entries didn't line up
            -- across reagents. Grid layout:
            --   Col 1  (x=REAG_NAME_COL_START, w=REAG_NAME_COL_W): reagent name
            --   Col 2  (x=REAG_NEED_COL_START, w=REAG_NEED_COL_W): "need N"
            --   Col 3+ (x=REAG_TOONS_START + col*REAG_TOON_CELL_W): per-toon cells
            -- When toons overflow the row width, wrap to a new grid row that
            -- starts at Col 3 (leaving Col 1 and Col 2 empty on wrap rows) --
            -- operator's explicit ask so the reagent name doesn't repeat.
            local REAG_NAME_COL_START = 4
            local REAG_NEED_COL_START = REAG_NAME_COL_START + REAG_NAME_COL_W
            local REAG_TOONS_START    = REAG_NEED_COL_START + REAG_NEED_COL_W
            local toonsAreaW          = math.max(REAG_TOON_CELL_W, detailW - REAG_TOONS_START - 4)
            local cellsPerRow         = math.max(1, math.floor(toonsAreaW / REAG_TOON_CELL_W))

            local perToonShort = {}  -- charName -> { reagentName -> shortAmount }
            for _, reag in ipairs(rec.reagents) do
                local counts = CountReagentAcrossToons(reag.itemID, reag.name)
                local acctTotal = 0
                -- Row 1, Col 1: reagent name.
                addCell(
                    string.format("|cffffffff%s|r", reag.name or "?"),
                    REAG_NAME_COL_START, dY, REAG_NAME_COL_W
                )
                -- Row 1, Col 2: "need N".
                addCell(
                    string.format("|cffaaaaaaneed %d|r", reag.count or 0),
                    REAG_NEED_COL_START, dY, REAG_NEED_COL_W
                )
                -- Col 3+: per-toon count cells; wrap when full.
                local col = 0
                local row = 0
                for _, entry in ipairs(counts) do
                    local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[entry.class]
                    local ccstr = (color and color.colorStr) or "ffffffff"
                    -- v0.3.2.3: color the count green when the toon has enough
                    -- of this reagent for the recipe (was a Unicode ✓ that
                    -- FRIZQT can't render). Green count is the visual signal.
                    local sufficient = entry.count >= (reag.count or 0)
                    local countColor = sufficient and "ff90ee90" or "ffcccccc"
                    addCell(
                        string.format("|c%s%s|r |c%s%d|r",
                                      ccstr, entry.charName, countColor, entry.count),
                        REAG_TOONS_START + col * REAG_TOON_CELL_W,
                        dY - row * REAG_ROW_H,
                        REAG_TOON_CELL_W
                    )
                    acctTotal = acctTotal + entry.count
                    -- Track shortfalls per-toon.
                    local need  = reag.count or 0
                    local short = need - entry.count
                    if short > 0 then
                        perToonShort[entry.charName] = perToonShort[entry.charName] or {}
                        perToonShort[entry.charName][reag.name] = short
                    end
                    col = col + 1
                    if col >= cellsPerRow then
                        col = 0
                        row = row + 1
                    end
                end
                -- Trailing "(total N)" as one more grid cell after the last
                -- per-toon cell -- wraps to a new grid row if the current one
                -- is already full, keeping the column alignment consistent.
                addCell(
                    string.format("|cff888888(total %d)|r", acctTotal),
                    REAG_TOONS_START + col * REAG_TOON_CELL_W,
                    dY - row * REAG_ROW_H,
                    REAG_TOON_CELL_W
                )
                local rowsUsed = row + 1  -- rows are 0-indexed above
                dY = dY - (rowsUsed * REAG_ROW_H) - 4   -- 4 px gap between reagents
            end

            -- Can-craft-now summary.
            local canCraft, cantCraft = {}, {}
            for _, entry in ipairs(allChars) do
                local shorts = perToonShort[entry.charName]
                local color  = RAID_CLASS_COLORS and RAID_CLASS_COLORS[entry.class]
                local ccstr  = (color and color.colorStr) or "ffffffff"
                local knows  = knownSet[entry.charName]
                if not shorts then
                    if knows then
                        table.insert(canCraft, string.format("|c%s%s|r", ccstr, entry.charName))
                    else
                        table.insert(canCraft, string.format(
                            "|c%s%s|r |cff888888(has mats, doesn't know recipe)|r",
                            ccstr, entry.charName
                        ))
                    end
                else
                    local shortParts = {}
                    for rn, amt in pairs(shorts) do
                        table.insert(shortParts, string.format("short %d %s", amt, rn))
                    end
                    if knows then
                        table.insert(cantCraft, string.format(
                            "|c%s%s|r |cff888888(%s)|r",
                            ccstr, entry.charName, table.concat(shortParts, ", ")
                        ))
                    end
                end
            end

            dY = dY - 6
            if #canCraft > 0 then
                addLine("|cff90ee90Can craft now on:|r  " .. table.concat(canCraft, "  ·  "))
            end
            if #cantCraft > 0 then
                addLine("|cffff8888Cannot craft on:|r  " .. table.concat(cantCraft, "  ·  "))
            end
        end
    end

    UpdateScrollSlider(reagDetailScroll, reagDetailChild, reagDetailSlider,
                       detailW, -dY + 2)
end

-- Same first-render-hidden-frame problem as the other tabs.
reagentsContent:SetScript("OnShow", function()
    if RenderReagents then RenderReagents() end
end)

-- ---------------------------------------------------------------------------
-- Cooldowns tab content (v0.4.0)
--   Per-character block: name/level on the left, rested XP on the right,
--   then indented list of active raid/dungeon lockouts with reset time
--   and boss progress. Expired lockouts are filtered at render time.
-- ---------------------------------------------------------------------------

local cdHeader = cooldownsContent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
cdHeader:SetPoint("TOPLEFT", cooldownsContent, "TOPLEFT", 0, 0)
cdHeader:SetText("|cff9cd3ffCooldowns|r")

local cdHint = cooldownsContent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
cdHint:SetPoint("TOPLEFT",  cooldownsContent, "TOPLEFT",  0, -20)
cdHint:SetPoint("TOPRIGHT", cooldownsContent, "TOPRIGHT", -16, -20)
cdHint:SetJustifyH("LEFT")
cdHint:SetText("Instance lockouts + rested XP + profession cooldowns + Chronoboon status per character. Instance data refreshes on login and each time you open this tab; profession cooldowns refresh when you open that toon's profession window; Chronoboon derived from captured bag/bank/mail.")

local cdScroll, cdChild, cdSlider = MakeScrollArea(cooldownsContent)
cdScroll:SetPoint("TOPLEFT",     cooldownsContent, "TOPLEFT",     0, -46)
-- v0.4.3.4: BOTTOMRIGHT inset by SCROLL_RESERVE, see craftingScroll comment.
cdScroll:SetPoint("BOTTOMRIGHT", cooldownsContent, "BOTTOMRIGHT", -SCROLL_RESERVE, 0)

-- Row pools: header row per character, "instance row" per lockout, and
-- "empty" line for characters with no active lockouts.
local cdHeaderRowPool   = {}   -- Frame with name/level/rested columns
local cdInstanceRowPool = {}   -- Frame with instance name / reset time / boss count
local cdEmptyRowPool    = {}   -- Single FontString for the "no active lockouts" note
-- v0.7.17 / WV-D-142: world buff support. Pools attached to
-- cooldownsContent per WV-B-010 -- avoids adding new module-scope locals
-- to a chunk that has repeatedly hit Lua 5.1's 200-local ceiling
-- (WV-D-046 / WV-D-050 / WV-D-087 / WV-D-094 / WV-D-116). Same shape
-- WV-D-094 used for cooldownRowPool.
cooldownsContent.subheaderPool    = {}   -- FontString "World buffs" / "Instance lockouts"
cooldownsContent.worldBuffRowPool = {}   -- Frame with icon + name + time-remaining
-- v0.6.0 / WV-D-094: cooldown-row pool. Attached to cooldownsContent
-- (an existing module-scope frame) per WV-D-087, not a new module-scope
-- local -- Sanctum.lua sits close to Lua 5.1's 200-local ceiling
-- (WV-D-046 / WV-D-050 / WV-D-087) and the module-scope-local sweep is
-- still parked. Factory GetCdCooldownRow is defined inside
-- RenderCooldowns for the same reason.
cooldownsContent.cooldownRowPool = {}

-- Format seconds-until-reset as a short human string.
function S.FormatResetIn(secs)  -- v0.6.2 / WV-D-096 moved from module-scope local
    if not secs or secs <= 0 then return "expired" end
    if secs < 3600 then
        return string.format("%dm", math.floor(secs / 60))
    elseif secs < 86400 then
        local h = math.floor(secs / 3600)
        local m = math.floor((secs % 3600) / 60)
        if m == 0 then return string.format("%dh", h) end
        return string.format("%dh %dm", h, m)
    else
        local d = math.floor(secs / 86400)
        local h = math.floor((secs % 86400) / 3600)
        if h == 0 then return string.format("%dd", d) end
        return string.format("%dd %dh", d, h)
    end
end

-- Format rested XP as "N% rested (K.k lvl)" or "max lvl" or "-".
function S.FormatRested(restedXP, maxXP, level)  -- v0.6.2 / WV-D-096 moved from module-scope local
    if level and level >= 60 then return "|cff888888max lvl|r" end
    if not restedXP or restedXP == 0 or not maxXP or maxXP == 0 then
        return "|cff888888none|r"
    end
    local pct   = math.floor((restedXP / maxXP) * 100)
    local lvls  = restedXP / maxXP
    -- Color the percentage green when near/above 100% (a full level of
    -- rested XP is the practical "ready to level fast" threshold).
    local color = (pct >= 100) and "ff90ee90" or "ffcccccc"
    return string.format("|c%s%d%% rested|r  |cff888888(%.1f lvl)|r", color, pct, lvls)
end

local function GetCdHeaderRow(idx)
    local r = cdHeaderRowPool[idx]
    if r then return r end

    r = CreateFrame("Frame", nil, cdChild)
    r:SetHeight(18)

    -- Name column (class-colored + " lvl N")
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    r.name:SetPoint("TOPLEFT", r, "TOPLEFT", 0, 0)
    r.name:SetJustifyH("LEFT")

    -- Rested column, right-anchored so it always lands at the row's right edge.
    r.rested = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.rested:SetPoint("RIGHT", r, "RIGHT", 0, 0)
    r.rested:SetJustifyH("RIGHT")

    cdHeaderRowPool[idx] = r
    return r
end

local function GetCdInstanceRow(idx)
    local r = cdInstanceRowPool[idx]
    if r then return r end

    r = CreateFrame("Frame", nil, cdChild)
    r:SetHeight(16)

    -- Instance name column (fixed width)
    r.iname = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.iname:SetPoint("LEFT", r, "LEFT", 16, 0)   -- indent under the character header
    r.iname:SetWidth(180); r.iname:SetJustifyH("LEFT")

    -- "reset in ..." column
    r.reset = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.reset:SetPoint("LEFT", r.iname, "RIGHT", 8, 0)
    r.reset:SetWidth(140); r.reset:SetJustifyH("LEFT")
    r.reset:SetTextColor(0.53, 0.53, 0.53)

    -- Boss-progress column ("3/10 bosses")
    r.bosses = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.bosses:SetPoint("LEFT", r.reset, "RIGHT", 8, 0)
    r.bosses:SetJustifyH("LEFT")

    cdInstanceRowPool[idx] = r
    return r
end

local function GetCdEmptyRow(idx)
    local fs = cdEmptyRowPool[idx]
    if fs then return fs end
    fs = cdChild:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    fs:SetJustifyH("LEFT")
    cdEmptyRowPool[idx] = fs
    return fs
end

-- v0.7.17 / WV-D-142: subheader + world-buff getters live INSIDE
-- RenderCooldowns (see below) per WV-B-010 -- nesting them avoids
-- consuming module-scope local slots that a chunk already at the
-- 200-local ceiling can't afford. Pool tables live on cooldownsContent
-- (same pattern as WV-D-094's cooldownRowPool).

RenderCooldowns = function()
    -- Hide all pooled visuals.
    for _, r in ipairs(cdHeaderRowPool)   do r:Hide() end
    for _, r in ipairs(cdInstanceRowPool) do r:Hide() end
    for _, r in ipairs(cdEmptyRowPool)    do r:Hide() end
    -- v0.6.0 / WV-D-094: hide cooldown-row pool too.
    for _, r in ipairs(cooldownsContent.cooldownRowPool) do r:Hide() end
    -- v0.7.17 / WV-D-142: hide world-buff + subheader pools too.
    for _, r in ipairs(cooldownsContent.subheaderPool)    do r:Hide() end
    for _, r in ipairs(cooldownsContent.worldBuffRowPool) do r:Hide() end

    local contentW = math.floor(cdScroll:GetWidth() - 4)
    if contentW < 100 then contentW = FRAME_W - 60 end

    -- Roster in the operator's chosen sort order (reuses CollectDisplay so
    -- the same sort setting from the Bags tab applies here too).
    local data = CollectDisplay()

    -- Filter expired lockouts at display time (SavedVariables keeps stale
    -- entries until the next capture rewrites the list).
    local now = time()

    -- v0.6.0 / WV-D-094: cooldown-row factory. Inside RenderCooldowns per
    -- WV-D-087 (no new module-scope local for the getter). Row shape:
    --   [Alchemy]  Transmute: Arcanite         ready in 14h 32m
    -- Three FontStrings: category tag (dim), recipe name (highlight),
    -- time-remaining (right-anchored). Layout mirrors GetCdInstanceRow.
    local COOLDOWN_COL_TAG_W    = 70   -- "[Alchemy]" fits in this
    local COOLDOWN_COL_NAME_W   = 200  -- recipe name column
    local cooldownPool = cooldownsContent.cooldownRowPool
    local function GetCdCooldownRow(idx)
        local r = cooldownPool[idx]
        if r then return r end
        r = CreateFrame("Frame", nil, cdChild)
        r:SetHeight(16)
        r.tag = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.tag:SetPoint("LEFT", r, "LEFT", 16, 0)
        r.tag:SetWidth(COOLDOWN_COL_TAG_W); r.tag:SetJustifyH("LEFT")
        r.tag:SetTextColor(0.53, 0.53, 0.53)  -- grey
        r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.name:SetPoint("LEFT", r.tag, "RIGHT", 4, 0)
        r.name:SetWidth(COOLDOWN_COL_NAME_W); r.name:SetJustifyH("LEFT")
        r.ready = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.ready:SetPoint("LEFT", r.name, "RIGHT", 8, 0)
        r.ready:SetJustifyH("LEFT")
        cooldownPool[idx] = r
        return r
    end

    local headerIdx    = 0
    local instanceIdx  = 0
    local emptyIdx     = 0
    local cooldownIdx  = 0
    local subheaderIdx = 0   -- v0.7.17 / WV-D-142
    local worldBuffIdx = 0   -- v0.7.17 / WV-D-142
    -- v0.6.1 / WV-D-095: bumped -2 → -18 (one CRAFT_LINE_H row worth
    -- of gap) so the first character header sits below the hint text
    -- instead of hugging it. Operator screenshot showed "Asunäh lvl 44"
    -- landing right under the two-line hint with no breathing room.
    local yOffset     = -18

    -- v0.7.17 / WV-D-142: nested getter factories (per WV-B-010 -- no
    -- new module-scope locals; both pools live on cooldownsContent).
    local subheaderPool     = cooldownsContent.subheaderPool
    local worldBuffPool     = cooldownsContent.worldBuffRowPool
    local function GetCdSubheaderRow(idx)
        local fs = subheaderPool[idx]
        if fs then return fs end
        fs = cdChild:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetJustifyH("LEFT")
        fs:SetTextColor(0.75, 0.75, 0.75)  -- slightly dim vs bright highlight
        subheaderPool[idx] = fs
        return fs
    end
    local function GetCdWorldBuffRow(idx)
        local r = worldBuffPool[idx]
        if r then return r end
        r = CreateFrame("Frame", nil, cdChild)
        r:SetHeight(16)
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(14, 14)
        r.icon:SetPoint("LEFT", r, "LEFT", 16, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)  -- crop the default border
        r.wname = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.wname:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
        r.wname:SetWidth(260); r.wname:SetJustifyH("LEFT")
        r.wremain = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.wremain:SetPoint("LEFT", r.wname, "RIGHT", 8, 0)
        r.wremain:SetJustifyH("LEFT")
        r.wremain:SetTextColor(0.53, 0.53, 0.53)
        worldBuffPool[idx] = r
        return r
    end

    for _, d in ipairs(data) do
        -- Character header row
        headerIdx = headerIdx + 1
        local h = GetCdHeaderRow(headerIdx)
        h:SetWidth(contentW)
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 0, yOffset)

        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[d.class]
        local cstr  = (color and color.colorStr) or "ffffffff"
        h.name:SetText(string.format(
            "|c%s%s|r  |cff888888lvl %d|r",
            cstr, d.name or "?", d.level or 0
        ))
        h.rested:SetText(S.FormatRested(d.restedXP, d.maxXP, d.level))
        h:Show()
        yOffset = yOffset - 18

        -- v0.7.17 / WV-D-142: "World buffs" subsection. Always visible;
        -- filters expired at display time (SavedVariables keeps stale
        -- entries until UNIT_AURA fires and CaptureWorldBuffs overwrites).
        subheaderIdx = subheaderIdx + 1
        local wbLabel = GetCdSubheaderRow(subheaderIdx)
        wbLabel:ClearAllPoints()
        wbLabel:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 4, yOffset)
        wbLabel:SetText("World buffs")
        wbLabel:Show()
        yOffset = yOffset - 14

        local activeBuffs = {}
        if d.worldBuffs then
            for id, wb in pairs(d.worldBuffs) do
                if wb.expiresAt and wb.expiresAt > now then
                    table.insert(activeBuffs, {
                        id = id, name = wb.name, icon = wb.icon,
                        expiresAt = wb.expiresAt,
                    })
                end
            end
        end
        -- Sort by soonest-expiring first (matches lockouts convention).
        table.sort(activeBuffs, function(a, b)
            return (a.expiresAt or 0) < (b.expiresAt or 0)
        end)

        if #activeBuffs == 0 then
            emptyIdx = emptyIdx + 1
            local e = GetCdEmptyRow(emptyIdx)
            e:SetWidth(contentW)
            e:ClearAllPoints()
            e:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 16, yOffset)
            e:SetText("(no active world buffs)")
            e:Show()
            yOffset = yOffset - 16
        else
            for _, wb in ipairs(activeBuffs) do
                worldBuffIdx = worldBuffIdx + 1
                local wr = GetCdWorldBuffRow(worldBuffIdx)
                wr:SetWidth(contentW - 16)
                wr:ClearAllPoints()
                wr:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 0, yOffset)
                if wb.icon then wr.icon:SetTexture(wb.icon) end
                wr.wname:SetText(wb.name or ("Spell " .. tostring(wb.id)))
                wr.wremain:SetText(S.FormatResetIn(wb.expiresAt - now))
                wr:Show()
                yOffset = yOffset - 16
            end
        end

        -- "Instance lockouts" subsection subheader (v0.7.17 / WV-D-142
        -- adds this label for symmetry with World buffs; empty state text
        -- kept from v0.4.0).
        subheaderIdx = subheaderIdx + 1
        local ilLabel = GetCdSubheaderRow(subheaderIdx)
        ilLabel:ClearAllPoints()
        ilLabel:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 4, yOffset)
        ilLabel:SetText("Instance lockouts")
        ilLabel:Show()
        yOffset = yOffset - 14

        -- Filter to active (non-expired) lockouts
        local active = {}
        if d.instances then
            for _, inst in ipairs(d.instances) do
                if inst.resetAt and inst.resetAt > now then
                    table.insert(active, inst)
                end
            end
        end

        -- Sort active lockouts by soonest-reset first so the operator sees
        -- what's expiring first.
        table.sort(active, function(a, b) return (a.resetAt or 0) < (b.resetAt or 0) end)

        if #active == 0 then
            emptyIdx = emptyIdx + 1
            local e = GetCdEmptyRow(emptyIdx)
            e:SetWidth(contentW)
            e:ClearAllPoints()
            e:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 16, yOffset)
            e:SetText("(no active instance lockouts)")
            e:Show()
            yOffset = yOffset - 16
        else
            for _, inst in ipairs(active) do
                instanceIdx = instanceIdx + 1
                local r = GetCdInstanceRow(instanceIdx)
                r:SetWidth(contentW - 16)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 0, yOffset)
                -- Raid names in a subtle amber so raids stand out from
                -- dungeons at a glance -- both still readable.
                local nameColor = inst.isRaid and "ffe5b04d" or "ffcccccc"
                r.iname:SetText(string.format("|c%s%s|r", nameColor, inst.name or "?"))
                r.reset:SetText(string.format("reset in %s", S.FormatResetIn(inst.resetAt - now)))
                -- v0.7.8 / WV-D-117: type-guard maxBosses/defeatedBosses
                -- per WV-B-002. Pre-v0.7.8 captures on Classic Era stored
                -- a difficultyName string ("Normal") in the maxBosses slot
                -- (see CaptureInstances comment). Those stale records live
                -- in SanctumDB until UPDATE_INSTANCE_INFO fires on next
                -- login and CaptureInstances overwrites them; until then
                -- the render must tolerate the wrong type. A plain
                -- truthy check passes for the string and the compare
                -- crashes -- explicit type() gate skips the row cleanly.
                if type(inst.maxBosses) == "number" and inst.maxBosses > 0 then
                    local defeated = tonumber(inst.defeatedBosses) or 0
                    r.bosses:SetText(string.format("%d/%d bosses",
                        defeated, inst.maxBosses))
                else
                    r.bosses:SetText("")
                end
                r:Show()
                yOffset = yOffset - 16
            end
        end

        -- v0.6.0 / WV-D-094: per-recipe cooldowns block. Only rendered
        -- when this toon has any captured cooldowns (never opened a
        -- profession window with a cooldown recipe => no rows at all,
        -- rather than a "none captured" placeholder that would compete
        -- with the "no active lockouts" one above and read as clutter).
        -- v0.6.3 / WV-D-097: build the cooldown-row list up-front so
        -- Chronoboon status (a synthetic row derived from captured
        -- inventory, NOT from d.cooldowns) and profession cooldowns
        -- (from d.cooldowns) can share the same sort + render loop.
        -- Empty list => no rows shown, matching v0.6.0 behavior.
        local cdList = {}

        -- Chronoboon status (Classic Era Anniversary). Supercharged =
        -- stored + ready to pop; empty-only = need snapshot first.
        -- Displayed as ready-NOW (readyAt=0) so it sorts to the top
        -- of the toon's cooldown block -- the ready-to-pop signal is
        -- what the operator wants to see first when scanning the tab.
        -- If the toon has NEITHER item, no Chronoboon row -- same
        -- discipline profession cooldowns use (silent when uncaptured).
        local storedN = S.CountItemOnCharacter(d, S.CHRONOBOON_SUPERCHARGED_ITEM_ID)
        local emptyN  = S.CountItemOnCharacter(d, S.CHRONOBOON_EMPTY_ITEM_ID)
        -- v0.6.4 / WV-D-098: name column stays short (just "Chronoboon"
        -- or "Chronoboon (xN)"); the stored/empty state lives in the
        -- right-hand STATUS column via statusText + statusColor, same
        -- shape as instance-lockout "reset in Xh Ym" and profession
        -- "ready in Xh Ym". Fixes v0.6.3's wrap where the empty label
        -- "Chronoboon: empty (snapshot before raid)" overflowed the
        -- 200-px name column and its wrapped second line collided with
        -- the "ready NOW" tag. Also fixes v0.6.3's semantic bug where
        -- an empty Displacer showed "ready NOW" -- misleading, since
        -- an empty Chronoboon is the opposite of ready.
        if storedN > 0 then
            table.insert(cdList, {
                name        = (storedN > 1)
                                 and string.format("Chronoboon (x%d)", storedN)
                                 or  "Chronoboon",
                readyAt     = 0,
                profession  = "Item",
                statusText  = "stored -- ready to pop",
                statusColor = "ff40dd40",  -- green: positive, raid-ready
            })
        elseif emptyN > 0 then
            table.insert(cdList, {
                name        = "Chronoboon",
                readyAt     = 0,
                profession  = "Item",
                statusText  = "empty -- snapshot before raid",
                statusColor = "ffe5b04d",  -- amber: attention needed
            })
        end

        if d.cooldowns then
            for recipeName, entry in pairs(d.cooldowns) do
                table.insert(cdList, {
                    name       = recipeName,
                    readyAt    = entry.readyAt or 0,
                    profession = entry.sourceProfession or "?",
                })
            end
        end

        if #cdList > 0 then
            -- Sort: ready first (readyAt <= now), then soonest to
            -- become ready, then alpha for stable ordering.
            table.sort(cdList, function(a, b)
                local ar = (a.readyAt or 0) <= now
                local br = (b.readyAt or 0) <= now
                if ar ~= br then return ar end       -- ready before pending
                if a.readyAt ~= b.readyAt then       -- soonest-first
                    return (a.readyAt or 0) < (b.readyAt or 0)
                end
                return (a.name or "") < (b.name or "")
            end)
            for _, cd in ipairs(cdList) do
                cooldownIdx = cooldownIdx + 1
                local r = GetCdCooldownRow(cooldownIdx)
                r:SetWidth(contentW - 16)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 0, yOffset)
                r.tag:SetText(string.format("[%s]", cd.profession))
                r.name:SetText(cd.name)
                -- v0.6.4 / WV-D-098: status column priority --
                --   1. custom statusText (Chronoboon: stored vs empty)
                --   2. readyAt <= now => green "ready NOW"
                --   3. readyAt > now  => "ready in Xh Ym"
                if cd.statusText then
                    r.ready:SetText(string.format(
                        "|c%s%s|r",
                        cd.statusColor or "ffffffff",
                        cd.statusText))
                elseif cd.readyAt <= now then
                    -- Ready NOW -- green so it visually pops from the
                    -- pending rows below (mirrors the amber/grey raid
                    -- vs dungeon cue in the instance list above).
                    r.ready:SetText("|cff40dd40ready NOW|r")
                else
                    r.ready:SetText(string.format(
                        "ready in %s", S.FormatResetIn(cd.readyAt - now)))
                end
                r:Show()
                yOffset = yOffset - 16
            end
        end

        -- Gap between characters.
        yOffset = yOffset - 6
    end

    -- Empty roster fallback.
    if #data == 0 then
        emptyIdx = emptyIdx + 1
        local e = GetCdEmptyRow(emptyIdx)
        e:SetWidth(contentW)
        e:ClearAllPoints()
        e:SetPoint("TOPLEFT", cdChild, "TOPLEFT", 0, -2)
        e:SetText("|cff888888No characters captured yet.|r")
        e:Show()
        yOffset = -2 - 16
    end

    UpdateScrollSlider(cdScroll, cdChild, cdSlider, contentW, -yOffset + 2)
end

cooldownsContent:SetScript("OnShow", function()
    if RenderCooldowns then RenderCooldowns() end
end)

-- ---------------------------------------------------------------------------
-- Upgrades tab content (v0.4.3)
--   Given a selected target character, scan every character's bag + bank +
--   mail for items that would be equippable upgrades over what the target
--   is currently wearing. Filters: slot match, minLevel <= target.level,
--   class-appropriate armor type, ilvl > currently-equipped ilvl. Lists
--   ALL matching items per slot (operator explicit request), sorted by
--   ilvl desc, grouped by slot. Weapon proficiency intentionally not
--   filtered in v1 -- game marks unusable weapons in red already.
-- ---------------------------------------------------------------------------

-- Class -> allowed armor subtypes.
local CLASS_ARMOR_ALLOWED = {
    WARRIOR = { Cloth=true, Leather=true, Mail=true, Plate=true, Shields=true },
    PALADIN = { Cloth=true, Leather=true, Mail=true, Plate=true, Shields=true },
    HUNTER  = { Cloth=true, Leather=true, Mail=true },
    SHAMAN  = { Cloth=true, Leather=true, Mail=true, Shields=true },
    ROGUE   = { Cloth=true, Leather=true },
    DRUID   = { Cloth=true, Leather=true },
    PRIEST  = { Cloth=true },
    MAGE    = { Cloth=true },
    WARLOCK = { Cloth=true },
}

-- Which armor subTypes GetItemInfo returns (we compare against these).
-- Everything else (Miscellaneous, weapons) bypasses the armor filter.
local ARMOR_SUBTYPES = { Cloth=true, Leather=true, Mail=true, Plate=true, Shields=true }

-- Vanilla inventory-slot IDs -> label. Order matters for the render order.
local SLOT_LABELS_ORDERED = {
    { id =  1, label = "Head" },
    { id =  2, label = "Neck" },
    { id =  3, label = "Shoulder" },
    { id = 15, label = "Back" },
    { id =  5, label = "Chest" },
    { id =  9, label = "Wrist" },
    { id = 10, label = "Hands" },
    { id =  6, label = "Waist" },
    { id =  7, label = "Legs" },
    { id =  8, label = "Feet" },
    { id = 11, label = "Ring 1" },
    { id = 12, label = "Ring 2" },
    { id = 13, label = "Trinket 1" },
    { id = 14, label = "Trinket 2" },
    { id = 16, label = "Main hand" },
    { id = 17, label = "Off hand" },
    { id = 18, label = "Ranged" },
}

-- equipLoc string -> list of slot IDs it can go into. INVTYPE_2HWEAPON goes
-- into main hand only (blocks off hand). INVTYPE_WEAPON goes into either
-- hand for dual-wield-capable classes; we accept both slots and let the
-- operator judge (per the "no weapon proficiency filter" scope).
local EQUIPLOC_TO_SLOTS = {
    INVTYPE_HEAD           = { 1 },
    INVTYPE_NECK           = { 2 },
    INVTYPE_SHOULDER       = { 3 },
    INVTYPE_CLOAK          = { 15 },
    INVTYPE_CHEST          = { 5 },
    INVTYPE_ROBE           = { 5 },
    INVTYPE_WRIST          = { 9 },
    INVTYPE_HAND           = { 10 },
    INVTYPE_WAIST          = { 6 },
    INVTYPE_LEGS           = { 7 },
    INVTYPE_FEET           = { 8 },
    INVTYPE_FINGER         = { 11, 12 },
    INVTYPE_TRINKET        = { 13, 14 },
    INVTYPE_WEAPON         = { 16, 17 },
    INVTYPE_2HWEAPON       = { 16 },
    INVTYPE_WEAPONMAINHAND = { 16 },
    INVTYPE_WEAPONOFFHAND  = { 17 },
    INVTYPE_SHIELD         = { 17 },
    INVTYPE_HOLDABLE       = { 17 },
    INVTYPE_RANGED         = { 18 },
    INVTYPE_RANGEDRIGHT    = { 18 },
    INVTYPE_THROWN         = { 18 },
    INVTYPE_RELIC          = { 18 },
}

-- Blizzard item-quality colors (Poor .. Epic + Legendary). Used to color
-- candidate item names in the list.
local QUALITY_COLORS = {
    [0] = "ff9d9d9d",  -- Poor (grey)
    [1] = "ffffffff",  -- Common (white)
    [2] = "ff1eff00",  -- Uncommon (green)
    [3] = "ff0070dd",  -- Rare (blue)
    [4] = "ffa335ee",  -- Epic (purple)
    [5] = "ffff8000",  -- Legendary (orange)
}

-- Header + hint (static).
local upHeader = upgradesContent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
upHeader:SetPoint("TOPLEFT", upgradesContent, "TOPLEFT", 0, 0)
upHeader:SetText("|cff9cd3ffGear Upgrades|r")

local upHint = upgradesContent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
upHint:SetPoint("TOPLEFT",  upgradesContent, "TOPLEFT",  0, -20)
upHint:SetPoint("TOPRIGHT", upgradesContent, "TOPRIGHT", -16, -20)
upHint:SetJustifyH("LEFT")
upHint:SetText("Pick a character to see equippable upgrades from all bags + bank + mail across every toon. Filters: slot match, level requirement met, armor-class appropriate, ilvl higher than equipped, and NOT soulbound elsewhere. Weapon proficiency not filtered -- verify usable in-game.")

-- Character chip row (mirrors the Reagents-tab profession chips).
-- v0.4.3.3: wrapped in a horizontal ScrollFrame -- with 9+ characters the
-- chip row overflows the frame width. Mouse-wheel scrolls horizontally
-- through hidden chips. The scroll child (upChipsAnchor) is sized in
-- RenderUpgrades to match the total chip-row width so the horizontal
-- scroll range comes out correct.
-- v0.4.3.4: added a visible horizontal slider (upChipsSlider) under the
-- chip row so scroll state is discoverable without operator having to guess
-- the wheel-over-chips gesture. Slider auto-hides when all chips fit.
local upChipsScroll = CreateFrame("ScrollFrame", nil, upgradesContent)
upChipsScroll:SetPoint("TOPLEFT",  upgradesContent, "TOPLEFT",  0, -50)
upChipsScroll:SetPoint("TOPRIGHT", upgradesContent, "TOPRIGHT", 0, -50)
upChipsScroll:SetHeight(22)
upChipsScroll:EnableMouseWheel(true)

local upChipsAnchor = CreateFrame("Frame", nil, upChipsScroll)
upChipsAnchor:SetSize(1, 22)   -- resized in RenderUpgrades
upChipsScroll:SetScrollChild(upChipsAnchor)

-- v0.4.3.4: visible horizontal slider under the chip row. Same 12 px thickness
-- + Sanctum-blue thumb as the vertical sliders elsewhere. Anchored just below
-- upChipsScroll so it tracks the chip-row width automatically.
local upChipsSlider = CreateFrame("Slider", nil, upgradesContent)
upChipsSlider:SetPoint("TOPLEFT",  upChipsScroll, "BOTTOMLEFT",  0, -SCROLL_SLIDER_GAP)
upChipsSlider:SetPoint("TOPRIGHT", upChipsScroll, "BOTTOMRIGHT", 0, -SCROLL_SLIDER_GAP)
upChipsSlider:SetHeight(SCROLL_SLIDER_W)
upChipsSlider:SetOrientation("HORIZONTAL")
upChipsSlider:SetMinMaxValues(0, 0)
upChipsSlider:SetValueStep(1)
if upChipsSlider.SetObeyStepOnDrag then upChipsSlider:SetObeyStepOnDrag(true) end
upChipsSlider:SetValue(0)

local upChipsSliderBG = upChipsSlider:CreateTexture(nil, "BACKGROUND")
upChipsSliderBG:SetAllPoints(upChipsSlider)
upChipsSliderBG:SetColorTexture(0.10, 0.10, 0.15, 0.55)

local upChipsThumb = upChipsSlider:CreateTexture(nil, "ARTWORK")
upChipsThumb:SetTexture("Interface\\Buttons\\WHITE8X8")
upChipsThumb:SetSize(40, SCROLL_SLIDER_W)
upChipsThumb:SetVertexColor(0.30, 0.45, 0.60, 0.9)
upChipsSlider:SetThumbTexture(upChipsThumb)
upChipsSlider:Hide()

upChipsSlider:SetScript("OnValueChanged", function(self, value)
    upChipsScroll:SetHorizontalScroll(value)
end)

upChipsScroll:SetScript("OnMouseWheel", function(_, delta)
    local range = upChipsScroll:GetHorizontalScrollRange() or 0
    if range <= 0 then return end
    local cur   = upChipsScroll:GetHorizontalScroll() or 0
    local step  = 80
    local newV  = cur - delta * step   -- wheel-up scrolls right
    if newV < 0     then newV = 0     end
    if newV > range then newV = range end
    upChipsScroll:SetHorizontalScroll(newV)
    -- Keep the slider thumb in sync so wheel + drag agree.
    if upChipsSlider:IsShown() then upChipsSlider:SetValue(newV) end
end)

local upChipPool = {}

-- Detail scroll area (fills the rest of the tab, scrollable).
-- v0.4.3.4: TOPLEFT y bumped from -80 to -94 to leave room for the new
-- horizontal chip slider under the chip row (chip row: -50..-72, gap: -76,
-- slider: -76..-88, gap: -94). BOTTOMRIGHT inset by SCROLL_RESERVE so the
-- vertical slider sits inside the frame (see craftingScroll comment).
local upScroll, upChild, upSlider = MakeScrollArea(upgradesContent)
upScroll:SetPoint("TOPLEFT",     upgradesContent, "TOPLEFT",     0, -94)
upScroll:SetPoint("BOTTOMRIGHT", upgradesContent, "BOTTOMRIGHT", -SCROLL_RESERVE, 0)

local upFsPool = {}   -- shared FontString pool for section headers + rows

local function GetUpFs(idx, template)
    local fs = upFsPool[idx]
    if fs then return fs end
    fs = upChild:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    fs:SetJustifyH("LEFT")
    if fs.SetWordWrap then fs:SetWordWrap(false) end
    upFsPool[idx] = fs
    return fs
end

-- v0.4.3.10: mouse-capturing Button pool for candidate item rows.
-- Pool + factory live INSIDE RenderUpgrades (see below) rather than at
-- module scope -- v0.4.3.10 shipped them at module scope and pushed the
-- main chunk past Lua 5.1's 200-local ceiling (WV-D-046). The pool
-- persists across renders as a field on `upChild` (which is already
-- module-scope); the factory is a nested function inside RenderUpgrades.
-- Net module-scope local delta from the tooltip feature: zero.

-- Selection persisted so tab-switching doesn't lose the picked target.
local function GetUpSelection()
    SanctumDB.ui = SanctumDB.ui or {}
    SanctumDB.ui.upgrades = SanctumDB.ui.upgrades or {}
    return SanctumDB.ui.upgrades
end

-- Get a chip from the pool.
local function GetUpChip(idx)
    local c = upChipPool[idx]
    if c then return c end
    c = CreateFrame("Button", nil, upChipsAnchor)
    c:SetHeight(22)
    c.bg = c:CreateTexture(nil, "BACKGROUND")
    c.bg:SetAllPoints(c)
    c.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)
    c.label = c:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    c.label:SetPoint("CENTER", c, "CENTER", 0, 0)
    c:SetScript("OnEnter", function(self) self.bg:SetColorTexture(0.15, 0.20, 0.30, 0.7) end)
    c:SetScript("OnLeave", function(self)
        if self.isActive then self.bg:SetColorTexture(0.20, 0.30, 0.45, 0.85)
        else                  self.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6) end
    end)
    upChipPool[idx] = c
    return c
end

-- Iterate every item across every character (bag + bank + mail) and call
-- a visitor with (item, ownerName, ownerClass, location) for each.
local function VisitAllStoredItems(callback)
    for _, ch in pairs(SanctumDB.characters or {}) do
      if S.ShouldShowChar(ch) then    -- v0.7.0 / WV-D-106: faction filter
        for _, bag in pairs(ch.bags or {}) do
            for _, item in ipairs(bag) do
                callback(item, ch.name, ch.class, "bag")
            end
        end
        for _, bag in pairs(ch.bank or {}) do
            for _, item in ipairs(bag) do
                callback(item, ch.name, ch.class, "bank")
            end
        end
        for _, msg in ipairs(ch.mail or {}) do
            for _, a in ipairs(msg.attachments or {}) do
                callback(a, ch.name, ch.class, "mail")
            end
        end
      end
    end
end

RenderUpgrades = function()
    -- v0.4.3.11: item-row pool lives on upChild so it persists across
    -- renders without consuming a module-scope local (see WV-D-046).
    upChild.rowPool = upChild.rowPool or {}
    local rowPool   = upChild.rowPool

    -- Factory for a mouse-capturing item-row Button. Nested inside
    -- RenderUpgrades on purpose -- keeps the WV-D-046 200-local budget
    -- headroom. Each row is a Button that owns its own label FontString
    -- and carries the item's link + id. OnEnter shows the standard WoW
    -- GameTooltip via SetHyperlink; OnLeave hides it. OnClick delegates
    -- to HandleModifiedItemClick so shift-click drops the link into an
    -- open chat editbox (Blizzard's uniform modifier-click entry point).
    -- Left stripe subtly lights up on hover.
    local function getRow(idx)
        local r = rowPool[idx]
        if r then return r end
        r = CreateFrame("Button", nil, upChild)
        r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        r.bg = r:CreateTexture(nil, "BACKGROUND")
        r.bg:SetAllPoints(r)
        r.bg:SetColorTexture(0, 0, 0, 0)
        r.label = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        r.label:SetJustifyH("LEFT")
        if r.label.SetWordWrap then r.label:SetWordWrap(false) end
        r.label:SetPoint("LEFT",  r, "LEFT",  0, 0)
        r.label:SetPoint("RIGHT", r, "RIGHT", 0, 0)
        r:SetScript("OnEnter", function(self)
            self.bg:SetColorTexture(0.20, 0.30, 0.45, 0.30)
            local link = self.link or (self.itemID and ("item:" .. self.itemID))
            if link and GameTooltip then
                -- v0.4.3.13: dock tooltip's BOTTOMLEFT at the cursor tip so
                -- it opens UP-and-RIGHT from the pointer -- doesn't cover
                -- the item list below the hovered row. v0.4.3.12's
                -- ANCHOR_CURSOR put the tooltip's TOPLEFT at the cursor,
                -- which extended DOWN and hid the rows the operator was
                -- scanning. ANCHOR_NONE + manual SetPoint from the cursor
                -- position (via GetCursorPosition, scaled through UIParent)
                -- is the standard escape hatch when built-in anchor tokens
                -- don't fit. Small +4 px offset so the tooltip doesn't sit
                -- exactly on the cursor tip.
                GameTooltip:SetOwner(self, "ANCHOR_NONE")
                GameTooltip:ClearAllPoints()
                local cx, cy = GetCursorPosition()
                local scale  = (UIParent and UIParent.GetEffectiveScale
                                and UIParent:GetEffectiveScale()) or 1
                GameTooltip:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT",
                                     cx / scale + 4, cy / scale + 4)
                GameTooltip:SetHyperlink(link)
                GameTooltip:Show()
            end
        end)
        r:SetScript("OnLeave", function(self)
            self.bg:SetColorTexture(0, 0, 0, 0)
            if GameTooltip then GameTooltip:Hide() end
        end)
        r:SetScript("OnClick", function(self)
            local link = self.link or (self.itemID and ("item:" .. self.itemID))
            if link and HandleModifiedItemClick then
                HandleModifiedItemClick(link)
            end
        end)
        rowPool[idx] = r
        return r
    end

    for _, fs in ipairs(upFsPool)   do fs:Hide() end
    for _, c  in ipairs(upChipPool) do c:Hide()  end
    for _, r  in ipairs(rowPool)    do r:Hide()  end

    local contentW = math.floor(upScroll:GetWidth() - 4)
    if contentW < 100 then contentW = FRAME_W - 60 end

    local sel = GetUpSelection()

    -- Roster in operator's sort order (reuses CollectDisplay).
    local data = CollectDisplay()

    -- If the persisted target isn't in the roster (e.g., data was reset),
    -- fall back to the first character.
    local targetKey = sel.characterKey
    local target
    for _, d in ipairs(data) do
        if d.key == targetKey then target = d; break end
    end
    if not target and #data > 0 then
        target = data[1]
        sel.characterKey = target.key
    end

    -- Chip row: one clickable chip per character.
    local chipX = 0
    for i, d in ipairs(data) do
        local chip = GetUpChip(i)
        chip.label:SetText(d.name or "?")
        chip:SetWidth(math.max(70, chip.label:GetStringWidth() + 16))
        chip:ClearAllPoints()
        chip:SetPoint("LEFT", upChipsAnchor, "LEFT", chipX, 0)
        chip.isActive = (target and d.key == target.key)
        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[d.class]
        local ccstr = (color and color.colorStr) or "ffffffff"
        if chip.isActive then
            chip.bg:SetColorTexture(0.20, 0.30, 0.45, 0.85)
            chip.label:SetTextColor(0.60, 0.83, 1.00)
        else
            chip.bg:SetColorTexture(0.10, 0.10, 0.15, 0.6)
            -- Slightly dimmed class color for inactive chips.
            local r = tonumber(ccstr:sub(3, 4), 16) / 255
            local g = tonumber(ccstr:sub(5, 6), 16) / 255
            local b = tonumber(ccstr:sub(7, 8), 16) / 255
            chip.label:SetTextColor(r * 0.85, g * 0.85, b * 0.85)
        end
        chip:SetScript("OnClick", function()
            sel.characterKey = d.key
            if RenderUpgrades then RenderUpgrades() end
        end)
        chip:Show()
        chipX = chipX + chip:GetWidth() + 4
    end

    -- v0.4.3.3: size the chip scroll child to fit the full chip row so the
    -- horizontal scroll range comes out right. If chips fit within the
    -- viewport width, the scroll frame just shows everything (range = 0).
    local chipsViewW = math.floor(upChipsScroll:GetWidth())
    if chipsViewW < 100 then chipsViewW = FRAME_W - 24 end
    upChipsAnchor:SetSize(math.max(chipX, chipsViewW), 22)
    -- Reset horizontal scroll when the roster changes or a new chip is picked.
    -- Keeps the picked chip visible; if it's currently scrolled off, no bother
    -- to auto-track it -- operator can scroll back.
    if upChipsScroll:GetHorizontalScrollRange() and
       upChipsScroll:GetHorizontalScroll() > upChipsScroll:GetHorizontalScrollRange() then
        upChipsScroll:SetHorizontalScroll(upChipsScroll:GetHorizontalScrollRange())
    end
    -- v0.4.3.4: drive the visible horizontal slider from the chip-scroll
    -- range. Auto-hide when everything fits (range == 0). Kept in sync with
    -- the mouse-wheel handler via the OnValueChanged / wheel SetValue pair.
    local hRange = upChipsScroll:GetHorizontalScrollRange() or 0
    if hRange > 0 then
        upChipsSlider:SetMinMaxValues(0, hRange)
        if upChipsSlider:GetValue() > hRange then upChipsSlider:SetValue(hRange) end
        -- Size the thumb proportionally to how much of the row is visible.
        local viewFrac = math.max(0.1, math.min(1.0, chipsViewW / math.max(1, chipX)))
        upChipsThumb:SetWidth(math.max(24, math.floor(chipsViewW * viewFrac)))
        upChipsSlider:Show()
    else
        upChipsSlider:Hide()
        upChipsSlider:SetValue(0)
        upChipsScroll:SetHorizontalScroll(0)
    end

    -- --- Scan and render the upgrade list ---
    local fsIdx = 0
    local rowIdx = 0  -- v0.4.3.10: separate index for the mouseable item-row pool
    local yOffset = -2

    local function addLine(text, indent, height)
        fsIdx = fsIdx + 1
        local fs = GetUpFs(fsIdx)
        fs:SetWidth(contentW - (indent or 0))
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", upChild, "TOPLEFT", indent or 0, yOffset)
        fs:SetText(text or "")
        fs:Show()
        yOffset = yOffset - (height or 15)
    end

    -- v0.4.3.10: emit a candidate item row as a mouse-capturing Button so
    -- hover shows the standard WoW GameTooltip via SetHyperlink and
    -- shift-click drops the link into an open chat editbox (Blizzard's
    -- HandleModifiedItemClick handles the modifier logic). itemLink is
    -- preferred (carries enchant/gem/suffix data); if the capture missed
    -- it, itemID falls back to a bare "item:<id>" hyperlink which shows
    -- the base item.
    local function addItemRow(text, indent, height, itemLink, itemID)
        rowIdx = rowIdx + 1
        local r = getRow(rowIdx)
        r:SetSize(math.max(1, contentW - (indent or 0)), height or 15)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", upChild, "TOPLEFT", indent or 0, yOffset)
        r.label:SetText(text or "")
        r.link   = itemLink
        r.itemID = itemID
        r:Show()
        yOffset = yOffset - (height or 15)
    end

    if not target then
        addLine("|cff888888No characters captured yet.|r")
        UpdateScrollSlider(upScroll, upChild, upSlider, contentW, -yOffset + 2)
        return
    end

    -- Header line: "Trishya (Rogue, lvl 33)"
    local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[target.class]
    local ccstr = (color and color.colorStr) or "ffffffff"
    local classLabel = target.class and target.class:sub(1,1) .. target.class:sub(2):lower() or "?"
    addLine(string.format(
        "|c%s%s|r  |cff888888(%s, lvl %d)|r",
        ccstr, target.name or "?", classLabel, target.level or 0
    ), 0, 18)

    local armorAllowed = CLASS_ARMOR_ALLOWED[target.class or ""] or {}

    -- Pre-scan: bucket candidate items by which target-slot they might upgrade.
    -- Key insight: an item may not have equipLoc captured (older data or
    -- GetItemInfo miss); resolve at scan time via GetItemInfo when needed.
    local candidatesBySlot = {}  -- slotID -> [ {item, owner, class, loc, ilvl}, ... ]

    VisitAllStoredItems(function(item, ownerName, ownerClass, location)
        if not item.itemID then return end
        -- v0.6.5 / WV-D-105: soulbound-elsewhere filter. If the item is
        -- bound to a character OTHER than the target, the target can't
        -- equip it -- skip. Bound items on the target itself stay
        -- visible (they can equip; whether they choose to is their
        -- call). Nil bound == permissive (old captures without the
        -- field pass through as before, until re-captured).
        if item.bound and ownerName ~= (target and target.name) then return end
        local equipLoc, ilvl, minLevel, subType, quality =
            item.equipLoc, item.ilvl, item.minLevel, item.subType, item.quality
        -- v0.4.3.1: always try GetItemInfo backfill (was only when equipLoc
        -- or ilvl was missing). Old captures (before v0.4.3) didn't store
        -- minLevel, and the previous conditional missed them -- items with
        -- equipLoc+ilvl stored but minLevel nil slipped past the level
        -- filter as "level-0 required" and showed as upgrades for toons
        -- that couldn't equip them (operator Trinity lvl 21 saw ilvl 41
        -- neck pieces from Asunah's bank).
        -- v0.4.3.12: also backfill quality -- CaptureBags / CaptureBank
        -- weren't storing it, so bank-sourced upgrade rows rendered in
        -- white (default quality=1) even for greens/blues. Backfill fixes
        -- the display without needing a data re-capture.
        if GetItemInfo then
            local _, _, gquality, gilvl, gmin, _, gsub, _, geq = GetItemInfo(item.itemID)
            equipLoc = equipLoc or geq
            ilvl     = ilvl     or gilvl
            minLevel = minLevel or gmin
            subType  = subType  or gsub
            quality  = quality  or gquality
        end
        -- All four are required to decide "is this a valid, equippable
        -- upgrade for the target?" If any is still nil after backfill (item
        -- not in this session's cache), skip conservatively -- better to
        -- omit a legit upgrade than to show an unequippable one.
        if not equipLoc or not ilvl or not minLevel then return end
        local slots = EQUIPLOC_TO_SLOTS[equipLoc]
        if not slots then return end
        -- minLevel filter (strict now that we treat nil as "unknown, skip"
        -- rather than "no requirement").
        if minLevel > (target.level or 0) then return end
        -- v0.4.3.5: threshold tightened to exact match (ilvl <= target.level)
        -- per operator's explicit rule. Trade-off: some Vanilla items with
        -- ilvl > minLevel by a few points are legitimately equippable
        -- (Seer's Mantle ilvl 21 has minLevel ~16, so a lvl-19 char CAN wear
        -- it) but will be filtered out here. Operator prefers the false
        -- negative to the false positive. If a real upgrade goes missing we
        -- can loosen back to +1 or +2.
        --
        -- v0.4.3.4: safety net tightened from +10 to +5 -- operator observed
        -- ilvl-28 Shoulder (Silk Mantle of Gamn family) and ilvl-22..27 Back
        -- cloaks surfacing for a lvl-21 target. Some low-level Vanilla drops
        -- get itemLevel bumped above their actual usability while GetItemInfo
        -- reports a permissive minLevel. +5 catches these while still allowing
        -- reasonable low-level ilvl variance (e.g. green ilvl-24 at lvl 20).
        --
        -- v0.4.3.2 safety net: GetItemInfo occasionally returns minLevel=0
        -- for items that DO have equip restrictions (Blizzard enforces the
        -- restriction via flags not exposed to addons). Observed: Kodobone
        -- Necklace ilvl 41 slipping past on Trinity lvl 21. If ilvl is more
        -- than 10 above the target's level, the item is effectively always
        -- unequippable in Vanilla regardless of what minLevel claims -- gear
        -- doesn't scale that far above character level for legitimate
        -- low-minLevel equippables. Skip conservatively.
        if ilvl > (target.level or 0) + 2 then return end
        -- Armor filter: only if item's subType looks like armor.
        if ARMOR_SUBTYPES[subType or ""] and not armorAllowed[subType] then return end
        -- Push to every slot this item could fill.
        for _, slotID in ipairs(slots) do
            candidatesBySlot[slotID] = candidatesBySlot[slotID] or {}
            table.insert(candidatesBySlot[slotID], {
                item     = item,
                owner    = ownerName,
                ownClass = ownerClass,
                location = location,
                ilvl     = ilvl,
                subType  = subType,
                equipLoc = equipLoc,
                minLevel = minLevel,
                quality  = quality,  -- v0.4.3.12: use backfilled quality for row color
            })
        end
    end)

    -- Now walk the target's equipment slots and render each slot that has
    -- any candidate strictly better than currently equipped. (If nothing
    -- equipped, ANY candidate beats ilvl 0.)
    local totalUpgrades = 0
    for _, slotEntry in ipairs(SLOT_LABELS_ORDERED) do
        local slotID = slotEntry.id
        local equipped = target.equipped and target.equipped[slotID]
        local eqIlvl   = equipped and equipped.ilvl or 0

        local candidates = candidatesBySlot[slotID] or {}
        -- Filter to strictly-better-than-equipped.
        local better = {}
        for _, c in ipairs(candidates) do
            if (c.ilvl or 0) > eqIlvl then
                -- Also skip if this candidate IS the currently-equipped item
                -- (bag view sometimes shows equipped duplicates for gear you
                -- picked up and haven't equipped yet -- exclude by itemID
                -- match on the owning character only).
                if not (equipped and c.item.itemID == equipped.itemID and c.owner == target.name) then
                    table.insert(better, c)
                end
            end
        end
        if #better > 0 then
            -- Sort by ilvl desc, ties by name.
            table.sort(better, function(a, b)
                if a.ilvl ~= b.ilvl then return a.ilvl > b.ilvl end
                return (a.item.name or "") < (b.item.name or "")
            end)

            yOffset = yOffset - 6  -- gap before section header

            -- Slot header. v0.4.3.15: when there IS a currently-equipped
            -- item, render the header as a mouse-capturing row (same
            -- addItemRow pool as candidates) so hovering the "equipped:
            -- X" line shows the equipped item's tooltip -- symmetric with
            -- the candidate rows below and matches operator's mental
            -- model of "hover ANY item name on this tab to inspect it".
            -- Empty-slot headers stay as plain FontStrings (nothing to
            -- tooltip).
            local eqBit = ""
            local eqDisplayName
            if equipped then
                local qc = QUALITY_COLORS[equipped.quality or 1] or "ffffffff"
                -- Same link-parsed-name preference as candidate rows so
                -- random-suffix equipped items ("Cape of the Bear")
                -- match their tooltip.
                eqDisplayName = (equipped.link and equipped.link:match("|h%[(.-)%]|h"))
                                or equipped.name or "?"
                eqBit = string.format(
                    "  |cff888888(equipped: |r|c%s%s|r|cff888888, ilvl %d)|r",
                    qc, eqDisplayName, eqIlvl
                )
            else
                eqBit = "  |cff888888(no item equipped)|r"
            end
            local headerText = string.format("|cff9cd3ff%s|r%s", slotEntry.label, eqBit)
            if equipped then
                addItemRow(headerText, 0, 16, equipped.link, equipped.itemID)
            else
                addLine(headerText, 0, 16)
            end

            -- Candidate rows -- v0.4.3.10 uses addItemRow so each row is a
            -- mouse-capturing Button (hover -> tooltip, shift-click -> chat).
            for _, c in ipairs(better) do
                -- v0.4.3.12: prefer c.quality (backfilled from GetItemInfo)
                -- over c.item.quality (nil for bag/bank captures that
                -- didn't store the field). Falls back to Common/white if
                -- neither is available.
                local qc = QUALITY_COLORS[c.quality or c.item.quality or 1] or "ffffffff"
                -- v0.4.3.14: prefer the display name embedded in the item's
                -- link over the stored name. Vanilla random-suffix items
                -- share one itemID but each combination gets its own
                -- suffixID inside the link, and the link's "|h[Bracket
                -- Name]|h" carries the full "Base Name of the Owl" that
                -- GetItemInfo(itemID) collapses back to just "Base Name".
                -- Old captures fix themselves without a re-capture.
                local displayName = (c.item.link and c.item.link:match("|h%[(.-)%]|h"))
                                    or c.item.name or "?"
                local ownerColor = RAID_CLASS_COLORS and RAID_CLASS_COLORS[c.ownClass]
                local octstr = (ownerColor and ownerColor.colorStr) or "ffffffff"
                local locColor = (c.location == "mail") and "ffff8040"
                                 or (c.location == "bank") and "ff9cd3ff"
                                 or "ff888888"
                addItemRow(string.format(
                    "    |c%s%s|r  |cff888888ilvl %d|r  |cff888888from |r|c%s%s|r|cff888888's %s|r",
                    qc, displayName, c.ilvl,
                    octstr, c.owner or "?",
                    c.location
                ), 0, 15, c.item.link, c.item.itemID)
            end
            totalUpgrades = totalUpgrades + #better
        end
    end

    if totalUpgrades == 0 then
        yOffset = yOffset - 8
        addLine("|cff888888No upgrades found across all stored items for this character.|r")
        yOffset = yOffset - 6
        addLine("|cff888888(Have you visited banker + mailbox on every toon? Uncaptured stashes won't be scanned.)|r")
    end

    UpdateScrollSlider(upScroll, upChild, upSlider, contentW, -yOffset + 4)
end

upgradesContent:SetScript("OnShow", function()
    if RenderUpgrades then RenderUpgrades() end
end)

-- ---------------------------------------------------------------------------
-- Settings tab content
--   v0.3.0: roster sort selector.
--   v0.3.3: log-entries retained, location column show/hide, bag cell size,
--           reset-all-data button. Now wrapped in a scroll frame since the
--           full settings block overflows the tab's height.
-- ---------------------------------------------------------------------------

local settingsTitle = settingsContent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
settingsTitle:SetPoint("TOPLEFT", settingsContent, "TOPLEFT", 0, 0)
settingsTitle:SetText("|cff9cd3ffSettings|r")

-- Everything below the title lives in a scroll region.
local settingsScroll, settingsChild, settingsSlider = MakeScrollArea(settingsContent)
settingsScroll:SetPoint("TOPLEFT",     settingsContent, "TOPLEFT",     0, -26)
-- v0.4.3.4: BOTTOMRIGHT inset by SCROLL_RESERVE, see craftingScroll comment.
settingsScroll:SetPoint("BOTTOMRIGHT", settingsContent, "BOTTOMRIGHT", -SCROLL_RESERVE, 0)

-- v0.3.3: track all radio-group buttons across the tab so ApplyRosterSortUI
-- (renamed conceptually to ApplySettingsUI below) can re-check any group's
-- state after the persisted setting changes.
local sortButtons     = {}
local logCapButtons   = {}
local cellSizeButtons = {}
local locColumnButtons = {}   -- yes/no pair
local factionButtons  = {}   -- v0.7.0 / WV-D-106: all / Alliance / Horde
-- v0.7.7 / WV-D-116: bgButtons moved to S.bgButtons (per WV-B-010) to
-- free a module-scope local slot -- Lua 5.1's 200-local ceiling had fired
-- at v0.7.6 when the six new file-scope locals for the Background feature
-- (bgButtons + BG_OPTIONS + SetBackground + ApplyBackground + grp5 + h5)
-- pushed the main chunk past the limit.
S.bgButtons = S.bgButtons or {}   -- transparent / solid

-- ---- Helper: build a labeled radio group ----------------------------------
-- Returns a table of the created buttons so callers can query which is active.
--
-- Parameters:
--   parent       -- frame to anchor into (settingsChild)
--   yStart       -- top y-offset for the group's title label
--   title        -- text for the group's title label
--   options      -- { { id = ..., label = ... }, ... }
--   getSelected  -- function() returning the current selected id
--   onSelect     -- function(id) called when a button is clicked
-- Returns:
--   buttonsTable -- list of {id, check} entries (so caller can Show/Hide checks)
--   totalHeight  -- vertical space consumed by the group (title + rows)
local function BuildRadioGroup(parent, yStart, title, options, getSelected, onSelect)
    local titleFS = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    titleFS:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yStart)
    titleFS:SetText(title)

    local buttons = {}
    for i, opt in ipairs(options) do
        local btn = CreateFrame("Button", nil, parent)
        btn:SetSize(340, 22)
        btn:SetPoint("TOPLEFT", parent, "TOPLEFT", 18, yStart - 24 - (i - 1) * 26)

        btn.box = btn:CreateTexture(nil, "ARTWORK")
        btn.box:SetSize(18, 18)
        btn.box:SetPoint("LEFT", btn, "LEFT", 0, 0)
        btn.box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")

        btn.check = btn:CreateTexture(nil, "OVERLAY")
        btn.check:SetSize(18, 18)
        btn.check:SetPoint("CENTER", btn.box, "CENTER", 0, 0)
        btn.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        btn.check:Hide()

        btn.text = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        btn.text:SetPoint("LEFT", btn.box, "RIGHT", 8, 0)
        btn.text:SetText(opt.label)

        btn.optID = opt.id
        btn:SetScript("OnClick", function() onSelect(opt.id) end)
        table.insert(buttons, btn)
    end

    -- Sync check texture visibility with the current selection.
    buttons.refresh = function()
        local sel = getSelected()
        for _, b in ipairs(buttons) do
            if b.optID == sel then b.check:Show() else b.check:Hide() end
        end
    end

    local totalH = 24 + #options * 26 + 12   -- title + rows + trailing gap
    return buttons, totalH
end

-- ---- Setters (persist + refresh visible surfaces) -------------------------

-- v0.7.0 / WV-D-106: faction filter setter. Persists, refreshes every
-- tab that iterates the roster (Bags list, Crafting, Reagents,
-- Cooldowns, Upgrades). Strict per operator Q3 -- current char is
-- filtered out if their faction doesn't match, no exemption.
local function SetFactionFilter(id)
    SanctumDB.ui.factionFilter = id
    if factionButtons and factionButtons.refresh then factionButtons.refresh() end
    if RenderList      then RenderList()      end
    if RenderCrafting  then RenderCrafting()  end
    if RenderReagents  then RenderReagents()  end
    if RenderCooldowns then RenderCooldowns() end
    if RenderUpgrades  then RenderUpgrades()  end
end

local function SetRosterSort(sortID)
    SanctumDB.ui.rosterSort = sortID
    sortButtons.refresh()
    if RenderList     then RenderList()     end
    if RenderCrafting then RenderCrafting() end
end

local function SetLogCap(cap)
    SanctumDB.ui.itemsLogCap = cap
    logCapButtons.refresh()
    -- Trim the log immediately if the new cap is below current length.
    while #SanctumItemsLog > cap do
        table.remove(SanctumItemsLog, 1)
    end
end

local function SetCellSize(size)
    SanctumDB.ui.bagCellSize = size
    cellSizeButtons.refresh()
    if RenderBags then RenderBags() end
end

local function SetLocationColumn(id)
    SanctumDB.ui.showLocationColumn = (id == "yes")
    locColumnButtons.refresh()
    if RenderList then RenderList() end
end

-- v0.7.6 / WV-D-115: background setter. Persists to SanctumDB.ui.background
-- and re-runs ApplyBackground so the change is visible immediately without
-- a /reload.
-- v0.7.7 / WV-D-116: on S namespace per WV-B-010.
S.SetBackground = function(id)
    SanctumDB.ui.background = id
    if S.bgButtons and S.bgButtons.refresh then S.bgButtons.refresh() end
    if S.ApplyBackground then S.ApplyBackground() end
end

-- Preserve the historical name so RenderSettings and the ADDON_LOADED
-- dispatch don't break; it now refreshes every group.
ApplyRosterSortUI = function()
    if factionButtons.refresh  then factionButtons.refresh()  end  -- v0.7.0
    if sortButtons.refresh     then sortButtons.refresh()     end
    if logCapButtons.refresh   then logCapButtons.refresh()   end
    if cellSizeButtons.refresh then cellSizeButtons.refresh() end
    if locColumnButtons.refresh then locColumnButtons.refresh() end
    if S.bgButtons and S.bgButtons.refresh then S.bgButtons.refresh() end  -- v0.7.7
end

-- ---- Group definitions ----------------------------------------------------

local LOG_CAP_OPTIONS = {
    { id = 10,  label = "10 (most recent only)" },
    { id = 20,  label = "20 (default)" },
    { id = 50,  label = "50 (a week of typical play)" },
    { id = 100, label = "100 (long history)" },
}

local CELL_SIZE_OPTIONS = {
    { id = 28, label = "Small (28 px)" },
    { id = 34, label = "Medium (34 px, default)" },
    { id = 40, label = "Large (40 px)" },
}

local LOC_COL_OPTIONS = {
    { id = "yes", label = "Yes (show)" },
    { id = "no",  label = "No (hide -- other columns slide left to fill the space)" },
}

-- v0.7.0 / WV-D-106: faction filter options. First position in the
-- Settings tab per operator's ask. Strict filter -- when "Alliance" or
-- "Horde" is selected, EVERY tab hides characters of the other
-- faction, including the current character.
local FACTION_OPTIONS = {
    { id = "all",      label = "All (mix Alliance + Horde in every list)" },
    { id = "Alliance", label = "Alliance only" },
    { id = "Horde",    label = "Horde only" },
}

-- v0.7.6 / WV-D-115: Sanctum window background. Transparent is the default
-- (tiled tooltip texture at 0.85 alpha, world shows faintly through -- the
-- pre-v0.7.6 look); Solid is opaque black (WHITE8X8 at 1.0 alpha) for
-- operators who prefer no world visible behind the window.
-- v0.7.7 / WV-D-116: on S namespace per WV-B-010 (module-local ceiling fix).
S.BG_OPTIONS = {
    { id = "transparent", label = "Transparent (default -- world shows faintly through)" },
    { id = "solid",       label = "Solid (black)" },
}

-- ---- Build the groups sequentially, accumulating y-offset -----------------
local y = -2

-- v0.7.0 / WV-D-106: faction filter comes first (operator's ask).
local grp0, h0 = BuildRadioGroup(settingsChild, y, "Faction filter:",
    FACTION_OPTIONS,
    function() return SanctumDB.ui.factionFilter or "all" end,
    SetFactionFilter)
factionButtons = grp0
y = y - h0

local grp1, h1 = BuildRadioGroup(settingsChild, y, "Roster sort order:",
    SORT_OPTIONS,
    function() return SanctumDB.ui.rosterSort or "name" end,
    SetRosterSort)
sortButtons = grp1
y = y - h1

local grp2, h2 = BuildRadioGroup(settingsChild, y, "Items log entries retained (SanctumItemsLog):",
    LOG_CAP_OPTIONS,
    function() return SanctumDB.ui.itemsLogCap or 20 end,
    SetLogCap)
logCapButtons = grp2
y = y - h2

local grp3, h3 = BuildRadioGroup(settingsChild, y, "Bag grid cell size (Bags tab):",
    CELL_SIZE_OPTIONS,
    function() return SanctumDB.ui.bagCellSize or 34 end,
    SetCellSize)
cellSizeButtons = grp3
y = y - h3

local grp4, h4 = BuildRadioGroup(settingsChild, y, "Show location column in roster:",
    LOC_COL_OPTIONS,
    function() return (SanctumDB.ui.showLocationColumn ~= false) and "yes" or "no" end,
    SetLocationColumn)
locColumnButtons = grp4
y = y - h4

-- v0.7.6 / WV-D-115: Sanctum window background (last group in the settings
-- list, immediately above the Danger zone separator).
-- v0.7.7 / WV-D-116: reuse the grp4/h4 locals (no new file-scope locals)
-- and assign into S.bgButtons rather than a fresh local, per WV-B-010.
grp4, h4 = BuildRadioGroup(settingsChild, y, "Background:",
    S.BG_OPTIONS,
    function() return SanctumDB.ui.background or "transparent" end,
    S.SetBackground)
S.bgButtons = grp4
y = y - h4

-- ---- Separator + Reset-all-data button -----------------------------------
local sep = settingsChild:CreateTexture(nil, "ARTWORK")
sep:SetHeight(1)
sep:SetPoint("TOPLEFT",  settingsChild, "TOPLEFT",  0, y - 4)
sep:SetPoint("TOPRIGHT", settingsChild, "TOPRIGHT", -20, y - 4)
sep:SetColorTexture(0.35, 0.35, 0.40, 0.5)
y = y - 14

local resetLabel = settingsChild:CreateFontString(nil, "OVERLAY", "GameFontNormal")
resetLabel:SetPoint("TOPLEFT", settingsChild, "TOPLEFT", 0, y)
resetLabel:SetText("Danger zone:")
y = y - 24

-- v0.7.9 / WV-D-133: S.ForgetCharacter -- atomic delete of one character's
-- stored data from every Sanctum-owned surface. Called by the
-- SANCTUM_FORGET_CHAR popup (registered further down, right after
-- selectedKey comes into scope so its OnAccept can clear it too). Wipes
-- three places:
--   (1) SanctumDB.characters[key] -- roster / bags / bank / mail /
--       equipped / professions / cooldowns / recipes / instances
--   (2) SanctumDB.ui.upgrades.characterKey iff it was set to `key`
--       (so the Upgrades chip picker doesn't try to render a ghost target
--       until falling back to data[1] on next render)
--   (3) every SanctumItemsLog entry whose .character == key (walked in
--       reverse so table.remove indices don't shift entries we haven't
--       visited yet)
-- Silent by design -- no `print` -- because the row disappearing from
-- the roster on the caller's re-render IS the visible feedback. Returns
-- true on delete, false if the key wasn't present. Placed here on the S
-- namespace per WV-B-010; safe to call from any file-scope handler.
function S.ForgetCharacter(key)
    if not key or not SanctumDB or not SanctumDB.characters then return false end
    if not SanctumDB.characters[key] then return false end

    SanctumDB.characters[key] = nil

    if SanctumDB.ui and SanctumDB.ui.upgrades and SanctumDB.ui.upgrades.characterKey == key then
        SanctumDB.ui.upgrades.characterKey = nil
    end

    if SanctumItemsLog then
        for i = #SanctumItemsLog, 1, -1 do
            local entry = SanctumItemsLog[i]
            if entry and entry.character == key then
                table.remove(SanctumItemsLog, i)
            end
        end
    end

    return true
end

-- v0.7.13 / WV-D-142: first-load welcome popup. Explains the per-toon
-- bootstrap workflow (bank / mailbox / professions must be visited once
-- per character for Sanctum to capture that data) -- catches the
-- "installed but nothing shows" case that chat prints missed because
-- users were looking for a window not a chat line. One-shot per account:
-- PLAYER_LOGIN handler shows it only when SanctumDB.ui.welcomeShown is
-- false; OnAccept flips the flag to true so it never fires again. Set
-- welcomeShown = false in SavedVariables to re-fire manually.
-- preferredIndex = 3 avoids taint per Blizzard's guidance for popups
-- shown from an addon's own frame.
StaticPopupDialogs["SANCTUM_WELCOME"] = {
    text = "Welcome to Sanctum!\n\n" ..
           "Cross-character viewer for bags, gold, professions, cooldowns, and upgrades.\n\n" ..
           "To populate a character, log in as them and:\n" ..
           "  1. Visit the bank once\n" ..
           "  2. Open the mailbox once\n" ..
           "  3. Open each profession window (Alchemy, Herbalism, etc.)\n\n" ..
           "Type /sanctum help for the command list.\n" ..
           "Toggle the window with /sanctum or /sc.",
    button1 = "Got it",
    OnAccept = function()
        if SanctumDB and SanctumDB.ui then
            SanctumDB.ui.welcomeShown = true
        end
    end,
    OnCancel = function()
        -- Escape / X still counts as "shown" -- don't re-nag on next login.
        if SanctumDB and SanctumDB.ui then
            SanctumDB.ui.welcomeShown = true
        end
    end,
    timeout = 0, whileDead = 1, hideOnEscape = 1,
    preferredIndex = 3,   -- avoid taint per Blizzard's guidance
}

-- v0.3.3: reset-all-data uses a StaticPopup confirmation. Wipes the roster
-- (SanctumDB.characters), the items log (SanctumItemsLog), and the UI state
-- (SanctumDB.ui), then re-applies defaults and re-renders every tab.
StaticPopupDialogs["SANCTUM_RESET_CONFIRM"] = {
    text = "Really reset all Sanctum data?\n\nThis clears the roster, bags, gold, professions, recipes, and items log for ALL characters. Cannot be undone.",
    button1 = "Reset",
    button2 = "Cancel",
    OnAccept = function()
        if SanctumDB.characters then wipe(SanctumDB.characters) end
        SanctumDB.characters = {}
        if SanctumItemsLog then wipe(SanctumItemsLog) end
        if SanctumDB.ui and SanctumDB.ui.reagents then
            SanctumDB.ui.reagents = {}
        end
        if SanctumDB.ui and SanctumDB.ui.crafting then  -- WV-D-086
            SanctumDB.ui.crafting = {}
        end
        -- Re-capture the current character so the roster isn't left empty
        -- until the next event fires.
        if CaptureCurrent then CaptureCurrent() end
        if RenderList      then RenderList()      end
        if RenderBags      then RenderBags()      end
        if RenderCrafting  then RenderCrafting()  end
        if RenderReagents  then RenderReagents()  end
        if RenderCooldowns then RenderCooldowns() end
        if RenderUpgrades  then RenderUpgrades()  end
        print("|cff9cd3ffSanctum:|r all data reset. Current character re-captured.")
    end,
    timeout = 0, whileDead = 1, hideOnEscape = 1,
    preferredIndex = 3,   -- avoid taint per Blizzard's guidance
}

local resetBtn = CreateFrame("Button", nil, settingsChild, "UIPanelButtonTemplate")
resetBtn:SetSize(160, 24)
resetBtn:SetPoint("TOPLEFT", settingsChild, "TOPLEFT", 18, y)
resetBtn:SetText("Reset all data")
resetBtn:SetScript("OnClick", function()
    StaticPopup_Show("SANCTUM_RESET_CONFIRM")
end)
y = y - 40

-- WV-D-150: Feedback section. Email address in a small read-only-ish
-- EditBox so users can click, Ctrl+A, Ctrl+C to copy (WoW addons cannot
-- launch mail clients or copy to clipboard directly, so a selectable
-- EditBox is the standard "copy this address" pattern -- WeakAuras,
-- BigWigs, DBM all use it for URLs). The EditBox reverts to the
-- canonical address on any edit so the value is never accidentally
-- lost. Placed at the bottom of Settings because it is reference info.
--
-- WV-B-010: wrapped in do-end so the widget locals do NOT count against
-- the main chunk's 200-local ceiling (same fix as WV-D-148).
do
    local feedbackTitle = settingsChild:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    feedbackTitle:SetPoint("TOPLEFT", settingsChild, "TOPLEFT", 0, y)
    feedbackTitle:SetText("Feedback")
    y = y - 20

    local feedbackHint = settingsChild:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    feedbackHint:SetPoint("TOPLEFT", settingsChild, "TOPLEFT", 18, y)
    feedbackHint:SetText("Ideas, bug reports, feature requests -- click the address, Ctrl+A, Ctrl+C to copy:")
    feedbackHint:SetTextColor(0.75, 0.75, 0.75)
    y = y - 20

    local FEEDBACK_EMAIL = "dev@forsetiforge.dev"
    local feedbackBox = CreateFrame("EditBox", nil, settingsChild, "InputBoxTemplate")
    feedbackBox:SetSize(260, 22)
    feedbackBox:SetPoint("TOPLEFT", settingsChild, "TOPLEFT", 22, y)
    feedbackBox:SetAutoFocus(false)
    feedbackBox:SetFontObject("GameFontHighlight")
    feedbackBox:SetText(FEEDBACK_EMAIL)
    feedbackBox:SetCursorPosition(0)
    feedbackBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    feedbackBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    feedbackBox:SetScript("OnEnterPressed",  function(self) self:ClearFocus() end)
    feedbackBox:SetScript("OnTextChanged", function(self)
        if self:GetText() ~= FEEDBACK_EMAIL then
            self:SetText(FEEDBACK_EMAIL)
            self:SetCursorPosition(0)
            self:HighlightText()
        end
    end)
    y = y - 30
end

-- Size the scroll child to accommodate everything, update slider range.
local function SizeSettingsChild()
    local settingsW = math.floor(settingsScroll:GetWidth() - 4)
    if settingsW < 100 then settingsW = FRAME_W - 60 end
    UpdateScrollSlider(settingsScroll, settingsChild, settingsSlider,
                       settingsW, -y + 4)
end
SizeSettingsChild()

RenderSettings = function()
    ApplyRosterSortUI()  -- refreshes all four radio groups
    SizeSettingsChild()  -- recompute in case scroll width changed since load
end

settingsContent:SetScript("OnShow", function()
    if RenderSettings then RenderSettings() end
end)

local rowPool  = {}
local cellPool = {}
local selectedKey = nil

-- v0.7.9 / WV-D-133: SANCTUM_FORGET_CHAR popup -- right-click on a Bags-tab
-- roster row shows this. Uses the popup's `data` param to carry the
-- character key (Realm.Name) into OnAccept. Registered here (not up with
-- SANCTUM_RESET_CONFIRM) because OnAccept clears the module-scope
-- selectedKey when the deleted character was the selected one, and
-- selectedKey has to be in the closure's scope. Re-renders every tab so
-- the deletion is visible immediately across the UI.
--
-- Design notes: (1) recoverability is stated in the prompt text itself
-- (log in as the character again to re-capture) so the popup can stay
-- light -- one confirm button, standard escape-cancels behavior. This is
-- correct for the WoW Hardcore use case where character deletion is an
-- ordinary end-of-life event rather than a rare destructive action.
-- (2) `preferredIndex = 3` follows Blizzard's guidance to avoid taint
-- when a StaticPopup is invoked from an addon's own frame -- same as
-- SANCTUM_RESET_CONFIRM.
StaticPopupDialogs["SANCTUM_FORGET_CHAR"] = {
    text = "Remove %s from Sanctum?\n\nYou can restore this character by logging in as them again.",
    button1 = "Remove",
    button2 = "Cancel",
    OnAccept = function(self, data)
        local key = data
        if S.ForgetCharacter(key) then
            if selectedKey == key then selectedKey = nil end
            if RenderList      then RenderList()      end
            if RenderBags      then RenderBags()      end
            if RenderCrafting  then RenderCrafting()  end
            if RenderReagents  then RenderReagents()  end
            if RenderCooldowns then RenderCooldowns() end
            if RenderUpgrades  then RenderUpgrades()  end
        end
    end,
    timeout = 0, whileDead = 1, hideOnEscape = 1,
    preferredIndex = 3,   -- avoid taint per Blizzard's guidance
}

-- (RenderList and RenderBags are forward-declared as file-scope locals
-- in the tabs framework block above; do not re-declare them here or the
-- assignments below would rebind fresh locals and disconnect from the
-- tab dispatcher.)

local function GetRow(i)
    if rowPool[i] then return rowPool[i] end

    local row = CreateFrame("Button", nil, listAnchor)
    -- v0.7.9 / WV-D-133: right-click on a roster row opens the
    -- SANCTUM_FORGET_CHAR popup (registered below, after selectedKey
    -- comes into scope). Left-click behavior (select for bag grid)
    -- unchanged -- the OnClick handler in RenderList branches on the
    -- `button` argument. RegisterForClicks with both buttons is safe
    -- for every existing left-click handler because "AnyUp" is a
    -- superset; we're being more explicit here for the same effect.
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    -- v0.3.1.2: row width reduced by SCROLL_RESERVE so the RIGHT-anchored
    -- age column doesn't get clipped by the listScroll viewport edge.
    row:SetSize(FRAME_W - 24 - SCROLL_RESERVE, ROW_H)
    row:SetPoint("TOPLEFT", listAnchor, "TOPLEFT", 0, -(i - 1) * ROW_H)

    row.name    = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.name:SetWidth(95); row.name:SetJustifyH("LEFT")

    -- v0.3.1.3: loc trimmed 240 -> 210, slots trimmed 70 -> 55 so the
    -- RIGHT-anchored age column has room on the right after the row width
    -- shrunk by SCROLL_RESERVE in v0.3.1.2. Previously age was overlapping
    -- the tail of slots ("33 iter3m ago"). "Trade District / Stormwind City"
    -- (the longest location so far) still fits comfortably in 210 px.
    row.loc     = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.loc:SetPoint("LEFT", row.name, "RIGHT", 4, 0)
    row.loc:SetWidth(210); row.loc:SetJustifyH("LEFT")

    row.level   = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.level:SetPoint("LEFT", row.loc, "RIGHT", 4, 0)
    row.level:SetWidth(28); row.level:SetJustifyH("LEFT")

    -- v0.7.4 / WV-D-113: gold + slots dropped from 12pt to 11pt (still white).
    -- Blizzard's font templates only come in standard sizes (Small=10, Normal
    -- =12, Med=13, Large=14, ...); 11pt has no built-in template, so create
    -- from GameFontHighlight to inherit color + shadow + font file, then use
    -- SetFont to override the size to 11 while preserving the other font
    -- properties. GetFont returns (fontFile, height, flags); we re-apply the
    -- same file + flags at height 11. The row.name column stays at 12pt so
    -- the character name reads slightly larger than the numeric columns.
    -- v0.7.3 note kept for history: both GameFontNormal and GameFontHighlight
    -- inherit SystemFont_Med1 at 12pt Friz Quadrata; only color differs, so
    -- swapping template between them can't change perceived size.
    row.gold    = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    do
        local f, _, flags = row.gold:GetFont()
        row.gold:SetFont(f, 11, flags or "")
    end
    row.gold:SetPoint("LEFT", row.level, "RIGHT", 4, 0)
    -- v0.4.2.1: gold column trimmed 130 -> 100 to give slots enough room
    -- for the three-way "N / M / KK" format with 2-digit mail counts.
    -- "11g 22s 89c" (longest observed) fits in 100 px with room to spare.
    row.gold:SetWidth(100); row.gold:SetJustifyH("LEFT")

    row.slots   = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    do
        local f, _, flags = row.slots:GetFont()
        row.slots:SetFont(f, 11, flags or "")
    end
    row.slots:SetPoint("LEFT", row.gold, "RIGHT", 4, 0)
    -- v0.4.2.1: slots widened 70 -> 85 so "38 / 30 / 77" fits on one line
    -- (Asukä hit that with a full mailbox at v0.4.2). Row width unchanged
    -- because gold shrank by the same amount; age keeps its ~56 px clearance.
    row.slots:SetWidth(85); row.slots:SetJustifyH("LEFT")

    row.age     = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.age:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.age:SetJustifyH("RIGHT")

    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")

    rowPool[i] = row
    return row
end

local function GetCell(i)
    -- v0.3.3: cell size is set fresh in RenderBags each render so a live
    -- Settings-tab change takes effect on the next frame without needing
    -- a /reload. Initial size here is just a placeholder.
    if cellPool[i] then return cellPool[i] end

    local cell = CreateFrame("Frame", nil, bagAnchor)
    cell:SetSize(CELL - 2, CELL - 2)
    cell.icon = cell:CreateTexture(nil, "ARTWORK")
    cell.icon:SetAllPoints(cell)
    cell.count = cell:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    cell.count:SetPoint("BOTTOMRIGHT", cell, "BOTTOMRIGHT", -1, 1)
    cell:EnableMouse(true)
    cell:SetScript("OnEnter", function(self)
        if not self.link then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink(self.link)
        GameTooltip:Show()
    end)
    cell:SetScript("OnLeave", function() GameTooltip:Hide() end)

    cellPool[i] = cell
    return cell
end

function S.HideExtraRows(from)  -- v0.6.2 / WV-D-096 moved from module-scope local
    for i = from, #rowPool do rowPool[i]:Hide() end
end

local function HideExtraCells(from)
    for i = from, #cellPool do cellPool[i]:Hide() end
end

-- v0.3.1.4: totalRow -- a Sanctum-provided summary row at the bottom of the
-- roster, showing the sum of gold across all characters. Not part of the
-- character rowPool: it has no OnClick (nothing to select), only two visible
-- columns (label + gold), and it uses a warm amber (255/204/51) that isn't
-- any WoW class color so it can't be confused with a character.
--
-- Gold column x-offset (349) matches the character row's gold column so the
-- Total's coin string aligns visually with the character gold values above:
--   name gap(4) + name(95) + gap(4) + loc(210) + gap(4) + level(28) + gap(4) = 349
local TOTAL_ROW_R, TOTAL_ROW_G, TOTAL_ROW_B = 1.00, 0.80, 0.20  -- warm amber gold

local totalRow = CreateFrame("Frame", nil, listAnchor)
totalRow:SetSize(FRAME_W - 24 - SCROLL_RESERVE, ROW_H)

-- Optional thin separator above the Total row so it reads as a break, not
-- just another entry. Kept subtle: same amber tint, low alpha.
totalRow.sep = totalRow:CreateTexture(nil, "ARTWORK")
totalRow.sep:SetTexture("Interface\\Buttons\\WHITE8X8")
totalRow.sep:SetVertexColor(TOTAL_ROW_R, TOTAL_ROW_G, TOTAL_ROW_B, 0.25)
totalRow.sep:SetHeight(1)
totalRow.sep:SetPoint("TOPLEFT",  totalRow, "TOPLEFT",  4, 0)
totalRow.sep:SetPoint("TOPRIGHT", totalRow, "TOPRIGHT", -4, 0)

totalRow.label = totalRow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
totalRow.label:SetPoint("LEFT", totalRow, "LEFT", 4, 0)
totalRow.label:SetWidth(95); totalRow.label:SetJustifyH("LEFT")
totalRow.label:SetTextColor(TOTAL_ROW_R, TOTAL_ROW_G, TOTAL_ROW_B)
totalRow.label:SetText("Total")

totalRow.gold = totalRow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
totalRow.gold:SetPoint("LEFT", totalRow, "LEFT", 349, 0)
totalRow.gold:SetWidth(130); totalRow.gold:SetJustifyH("LEFT")
totalRow.gold:SetTextColor(TOTAL_ROW_R, TOTAL_ROW_G, TOTAL_ROW_B)

totalRow:Hide()  -- shown by RenderList when roster is non-empty

RenderList = function()
    local data = CollectDisplay()
    local totalGold = 0
    -- v0.3.3: location column show/hide -- controlled by Settings tab. When
    -- hidden, r.loc width is collapsed to 0 so the rest of the columns
    -- (level/gold/slots/age) slide left and reclaim the ~215 px it took.
    local showLoc = (SanctumDB.ui.showLocationColumn ~= false)
    for i, d in ipairs(data) do
        local row = GetRow(i)
        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[d.class]
        local cstr  = (color and color.colorStr) or "ffffffff"
        row.name:SetText(string.format("|c%s%s|r", cstr, d.name or "?"))
        if showLoc then
            row.loc:SetWidth(210)
            row.loc:SetText(FormatLocation(d.zone, d.subZone, d.parentZone))
        else
            row.loc:SetWidth(0.01)  -- practically zero; keeps LEFT/RIGHT anchors valid
            row.loc:SetText("")
        end
        row.level:SetText(tostring(d.level or 0))
        row.gold:SetText(GetCoinTextureString and GetCoinTextureString(d.gold or 0) or tostring(d.gold or 0))
        -- v0.4.2: three-way "N / M / K" split (bag / bank / mail). Shown
        -- whenever bank OR mail has been captured on this toon; zeros
        -- stand in for the uncaptured/empty side. Falls back to "N bag"
        -- only when NEITHER bank nor mail have been captured.
        local bagN  = SlotCount(d.bags) or 0
        local bankN = d.bank and SlotCount(d.bank) or nil
        local mailN = d.mail and S.MailAttachmentCount(d.mail) or nil
        if bankN or mailN then
            row.slots:SetText(string.format("%d / %d / %d", bagN, bankN or 0, mailN or 0))
        else
            -- v0.4.3.16: pluralise "bag" -> "bags" when count != 1.
            -- English convention: "1 bag", "0 bags", "2 bags", "32 bags".
            row.slots:SetText(string.format("%d bag%s", bagN, bagN == 1 and "" or "s"))
        end
        row.age:SetText(d.isCurrent and "|cff90ee90live|r" or S.FormatAge(d.updatedAt))
        row.data = d
        row:SetScript("OnClick", function(self, button)
            -- v0.7.9 / WV-D-133: right-click opens the FORGET popup;
            -- left-click preserves the select-for-bag-grid behavior.
            -- Key parsed into "Name (Realm)" for the prompt so the
            -- operator sees the character the way they think about it,
            -- not the internal Realm.Name key format.
            if button == "RightButton" then
                local key   = self.data.key
                local realm, name = key:match("^([^%.]+)%.(.+)$")
                local label = (name and realm) and (name .. " (" .. realm .. ")") or key
                StaticPopup_Show("SANCTUM_FORGET_CHAR", label, nil, key)
                return
            end
            selectedKey = self.data.key
            RenderBags()
        end)
        row:Show()
        totalGold = totalGold + (d.gold or 0)
    end
    S.HideExtraRows(#data + 1)

    -- v0.3.1.4: Total row at the bottom summing gold across all characters.
    -- Hidden when the roster is empty (nothing to total).
    local extraRows = 0
    if #data > 0 then
        totalRow:ClearAllPoints()
        totalRow:SetPoint("TOPLEFT", listAnchor, "TOPLEFT", 0, -#data * ROW_H)
        totalRow.gold:SetText(GetCoinTextureString
            and GetCoinTextureString(totalGold)
             or tostring(totalGold))
        totalRow:Show()
        extraRows = 1
    else
        totalRow:Hide()
    end

    -- v0.3.1.2: size the listAnchor (scroll child) to cover all visible rows
    -- and update the slider so it appears iff the roster overflows LIST_H.
    -- v0.3.1.4: include the total row in the content height.
    local rosterW = math.floor(listScroll:GetWidth())
    if rosterW < 100 then rosterW = FRAME_W - 24 - SCROLL_RESERVE end  -- first-render fallback
    UpdateScrollSlider(listScroll, listAnchor, listSlider,
                       rosterW, math.max(1, (#data + extraRows) * ROW_H))
end

RenderBags = function()
    local data = CollectDisplay()
    local selected
    for _, d in ipairs(data) do
        if d.key == selectedKey then selected = d; break end
    end

    -- v0.3.1.2: compute bag grid content width from the scroll viewport so
    -- the scroll child has a valid size in both the empty and populated case.
    local bagW = math.floor(bagScroll:GetWidth())
    if bagW < 100 then bagW = FRAME_W - 24 - SCROLL_RESERVE end

    if not selected then
        bagHeader:SetText("Select a character above.")
        HideExtraCells(1)
        bankSep:Hide()
        bankHeader:Hide()
        mailSep:Hide()
        mailHeader:Hide()
        UpdateScrollSlider(bagScroll, bagAnchor, bagSlider, bagW, 24)
        return
    end

    -- v0.1.8: use BuildSortedItems so the grid follows the same
    -- WV-D-014 priority order as /sanctum items and the log,
    -- instead of raw bag-slot order. v0.4.1: repeat for bank.
    -- v0.4.2: mail flatten (preserves inbox order rather than priority sort
    -- so items about to expire appear at the top).
    local flatBag  = BuildSortedItems(selected.bags)
    local flatBank = selected.bank and BuildSortedItems(selected.bank) or {}
    local flatMail = selected.mail and S.BuildMailFlat(selected.mail) or {}
    local mailMsgs = selected.mail and S.MailMessageWithAttachmentsCount(selected.mail) or 0

    -- v0.1.9: class-color the character name in the header (was hardcoded
    -- Sanctum blue). v0.4.1/v0.4.2: show bag / bank / mail split.
    local classColor = RAID_CLASS_COLORS and RAID_CLASS_COLORS[selected.class]
    local cstr = (classColor and classColor.colorStr) or "ff9cd3ff"
    local hasBank = selected.bank ~= nil
    local hasMail = selected.mail ~= nil
    -- v0.4.3.16: pluralise "bag" -> "bags" when count != 1. "bank" and
    -- "mail" stay singular -- they're location mass-nouns here, and
    -- "6 mails" / "32 banks" would read as "6 mail messages" / "32
    -- separate bank institutions" which isn't what the count means.
    local bagLabel = (#flatBag == 1) and "bag" or "bags"
    if hasBank or hasMail then
        -- Three-way split. Show 0 for whichever hasn't been captured yet.
        local hints = {}
        if not hasBank then table.insert(hints, "bank not captured") end
        if not hasMail then table.insert(hints, "mail not captured") end
        local hintStr = ""
        if #hints > 0 then
            hintStr = string.format("  |cff888888(%s -- visit banker/mailbox on this toon)|r",
                                    table.concat(hints, " / "))
        end
        bagHeader:SetText(string.format(
            "|c%s%s|r  --  %d %s  /  %d bank  /  %d mail%s",
            cstr, selected.name or "?", #flatBag, bagLabel, #flatBank, #flatMail, hintStr
        ))
    else
        bagHeader:SetText(string.format(
            "|c%s%s|r  --  %d %s  |cff888888(bank + mail not captured; visit banker/mailbox on this toon)|r",
            cstr, selected.name or "?", #flatBag, bagLabel
        ))
    end

    -- v0.3.3: read cell size fresh so a Settings-tab change takes effect
    -- on the next render pass. Cell size is set on every cell each frame
    -- so pool entries created at the old size get resized.
    local cellSize = GetCellSize()

    -- --- Bag grid ---
    for i, item in ipairs(flatBag) do
        local cell = GetCell(i)
        cell:SetSize(cellSize - 2, cellSize - 2)
        local col = (i - 1) % GRID_COLS
        local row = math.floor((i - 1) / GRID_COLS)
        cell:ClearAllPoints()
        cell:SetPoint("TOPLEFT", bagAnchor, "TOPLEFT", col * cellSize, -20 - row * cellSize)
        local icon = (GetItemIcon and GetItemIcon(item.itemID)) or "Interface\\Icons\\INV_Misc_QuestionMark"
        cell.icon:SetTexture(icon)
        cell.count:SetText((item.count and item.count > 1) and tostring(item.count) or "")
        cell.link = item.link
        cell:Show()
    end

    local bagRows   = math.ceil(#flatBag / GRID_COLS)
    local bagEndY   = -20 - math.max(1, bagRows) * cellSize   -- y position just below the bag grid
    local totalH    = -bagEndY + 4

    -- --- Bank section (only if captured) ---
    local endY = bagEndY   -- running "bottom of last section" y-coordinate
    if selected.bank then
        local sepY    = endY - 8      -- 8 px gap above the divider
        local labelY  = sepY - 4      -- 4 px below the divider
        local gridY   = labelY - 22   -- 22 px below the label -- room for the "Bank (N)" text

        bankSep:ClearAllPoints()
        bankSep:SetPoint("TOPLEFT",  bagAnchor, "TOPLEFT",  0, sepY)
        bankSep:SetPoint("TOPRIGHT", bagAnchor, "TOPRIGHT", 0, sepY)
        bankSep:Show()

        bankHeader:ClearAllPoints()
        bankHeader:SetPoint("TOPLEFT", bagAnchor, "TOPLEFT", 0, labelY)
        bankHeader:SetText(string.format("Bank  --  %d items", #flatBank))
        bankHeader:Show()

        for i, item in ipairs(flatBank) do
            -- Reuse the shared cell pool at indices past the bag grid.
            local cell = GetCell(#flatBag + i)
            cell:SetSize(cellSize - 2, cellSize - 2)
            local col = (i - 1) % GRID_COLS
            local row = math.floor((i - 1) / GRID_COLS)
            cell:ClearAllPoints()
            cell:SetPoint("TOPLEFT", bagAnchor, "TOPLEFT", col * cellSize, gridY - row * cellSize)
            local icon = (GetItemIcon and GetItemIcon(item.itemID)) or "Interface\\Icons\\INV_Misc_QuestionMark"
            cell.icon:SetTexture(icon)
            cell.count:SetText((item.count and item.count > 1) and tostring(item.count) or "")
            cell.link = item.link
            cell:Show()
        end

        local bankRows = math.ceil(#flatBank / GRID_COLS)
        endY = gridY - math.max(0, bankRows) * cellSize
    else
        bankSep:Hide()
        bankHeader:Hide()
    end

    -- --- Mail section (v0.4.2, only if captured) ---
    local cellsUsed = #flatBag + #flatBank
    if selected.mail then
        local sepY    = endY - 8
        local labelY  = sepY - 4
        local gridY   = labelY - 22

        mailSep:ClearAllPoints()
        mailSep:SetPoint("TOPLEFT",  bagAnchor, "TOPLEFT",  0, sepY)
        mailSep:SetPoint("TOPRIGHT", bagAnchor, "TOPRIGHT", 0, sepY)
        mailSep:Show()

        mailHeader:ClearAllPoints()
        mailHeader:SetPoint("TOPLEFT", bagAnchor, "TOPLEFT", 0, labelY)
        if #flatMail == 0 then
            mailHeader:SetText(string.format("Mail  --  0 items (%d messages, mostly money-only)", mailMsgs))
        else
            mailHeader:SetText(string.format(
                "Mail  --  %d items in %d message%s",
                #flatMail, mailMsgs, mailMsgs == 1 and "" or "s"
            ))
        end
        mailHeader:Show()

        for i, item in ipairs(flatMail) do
            local cell = GetCell(cellsUsed + i)
            cell:SetSize(cellSize - 2, cellSize - 2)
            local col = (i - 1) % GRID_COLS
            local row = math.floor((i - 1) / GRID_COLS)
            cell:ClearAllPoints()
            cell:SetPoint("TOPLEFT", bagAnchor, "TOPLEFT", col * cellSize, gridY - row * cellSize)
            local icon = (GetItemIcon and GetItemIcon(item.itemID)) or "Interface\\Icons\\INV_Misc_QuestionMark"
            cell.icon:SetTexture(icon)
            cell.count:SetText((item.count and item.count > 1) and tostring(item.count) or "")
            cell.link = item.link
            cell:Show()
        end
        cellsUsed = cellsUsed + #flatMail

        local mailRows = math.ceil(#flatMail / GRID_COLS)
        endY = gridY - math.max(0, mailRows) * cellSize
    else
        mailSep:Hide()
        mailHeader:Hide()
    end

    HideExtraCells(cellsUsed + 1)
    totalH = -endY + 4

    -- v0.3.1.2: total content height. Update slider so it appears iff the
    -- grid overflows the visible bag area.
    UpdateScrollSlider(bagScroll, bagAnchor, bagSlider, bagW, totalH)
end

local function RestorePosition()
    frame:ClearAllPoints()
    frame:SetPoint(
        SanctumDB.ui.point         or "CENTER",
        UIParent,
        SanctumDB.ui.relativePoint or "CENTER",
        SanctumDB.ui.x             or 0,
        SanctumDB.ui.y             or 0
    )
end

local function Toggle()
    if frame:IsShown() then
        frame:Hide()
    else
        -- v0.7.16: always open on Bags (the first tab), regardless of
        -- which tab was last selected. Operator ask -- opening on the
        -- last-selected tab was inconsistent (say, Settings) and made
        -- Sanctum feel like it "remembered" state the user didn't want.
        -- SelectTab still updates SanctumDB.ui.activeTab = "bags" so the
        -- persisted value stays consistent (matters for Render* code that
        -- reads it during OnShow paths).
        SelectTab("bags")
        frame:Show()
        -- v0.7.14 / WV-D-142: first-open welcome popup. Moved from
        -- PLAYER_LOGIN (v0.7.13) to Toggle so the popup shows when the
        -- user actively engages with the addon rather than the moment
        -- they log in. Better UX -- popup arrives in "learning mode"
        -- context. One-shot per account (guarded by welcomeShown flag
        -- set in the popup's OnAccept/OnCancel). Frame:Show() precedes
        -- so the popup layers on top of an already-visible window.
        if SanctumDB and SanctumDB.ui and not SanctumDB.ui.welcomeShown then
            if StaticPopup_Show then StaticPopup_Show("SANCTUM_WELCOME") end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Version check (WV-D-148): peer version gossip over the addon-comm channel.
-- ---------------------------------------------------------------------------
-- When another player running Sanctum is in our guild or party/raid, we
-- broadcast our ## Version: to them (silently -- the addon channel is
-- invisible to non-addon-users, no chat noise). If their version is newer
-- than ours, we print ONCE per session per version in chat.
-- Highest-seen version persists in SanctumDB.versionCheck across /reload.
--
-- Blizzard limits addon-comm prefix to 16 chars. "SanctumVer" fits.
--
-- WV-B-010: whole module wrapped in `do ... end` so its locals are scoped
-- to that block and do NOT count against the main chunk's 200-local
-- ceiling. Only the S.* fields we assign here are visible outside.
--
-- WV-B-001: every C_ChatInfo / IsInGuild / IsInGroup / IsInRaid call is
-- guarded. All are present on Classic Era 1.15.x; guard keeps the pattern
-- uniform with the rest of the addon.

do
    S.VERSION_PREFIX = "SanctumVer"
    local ourVersion = (GetAddOnMetadata and GetAddOnMetadata(ADDON_NAME, "Version")) or "0.0.0"
    S.ourVersion = ourVersion  -- exposed so the notification handler can read it too
    local sessionNotifiedVersion  -- resets on /reload

    local function ParseVersion(v)
        if type(v) ~= "string" then return nil end
        local major, minor, patch, suffix = v:match("^(%d+)%.(%d+)%.(%d+)(.*)$")
        if not major then return nil end
        return {
            major  = tonumber(major),
            minor  = tonumber(minor),
            patch  = tonumber(patch),
            suffix = suffix or "",
        }
    end

    local function CompareVersions(a, b)
        -- Returns 1 if a > b, -1 if a < b, 0 if equal or unparseable.
        -- Release ("") beats any pre-release suffix ("-fix2", "-rc1", "-beta").
        local pa, pb = ParseVersion(a), ParseVersion(b)
        if not pa or not pb then return 0 end
        if pa.major ~= pb.major then return pa.major > pb.major and 1 or -1 end
        if pa.minor ~= pb.minor then return pa.minor > pb.minor and 1 or -1 end
        if pa.patch ~= pb.patch then return pa.patch > pb.patch and 1 or -1 end
        if pa.suffix == pb.suffix then return 0 end
        if pa.suffix == "" then return 1 end
        if pb.suffix == "" then return -1 end
        return pa.suffix > pb.suffix and 1 or -1
    end

    function S.BroadcastVersion()
        if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
        if IsInGuild and IsInGuild() then
            C_ChatInfo.SendAddonMessage(S.VERSION_PREFIX, ourVersion, "GUILD")
        end
        if IsInRaid and IsInRaid() then
            C_ChatInfo.SendAddonMessage(S.VERSION_PREFIX, ourVersion, "RAID")
        elseif IsInGroup and IsInGroup() then
            C_ChatInfo.SendAddonMessage(S.VERSION_PREFIX, ourVersion, "PARTY")
        end
    end

    function S.HandleVersionMessage(prefix, message, channel, sender)
        if prefix ~= S.VERSION_PREFIX then return end
        if not message or message == "" then return end
        -- Ignore our own broadcast (loopback -- addon channel returns to sender).
        local shortSender = sender
        if Ambiguate then shortSender = Ambiguate(sender or "", "short") end
        if shortSender == (UnitName("player") or "") then return end
        -- Only care about strictly-newer versions.
        if CompareVersions(message, ourVersion) <= 0 then return end
        -- Persist highest-seen across /reload.
        SanctumDB = SanctumDB or {}
        SanctumDB.versionCheck = SanctumDB.versionCheck or {}
        local vc = SanctumDB.versionCheck
        if CompareVersions(message, vc.highestSeen or "0.0.0") > 0 then
            vc.highestSeen  = message
            vc.lastSeenFrom = shortSender
            vc.lastSeenAt   = time()
        end
        -- Print once per session per version (a still-higher version supersedes).
        if sessionNotifiedVersion and CompareVersions(message, sessionNotifiedVersion) <= 0 then
            return
        end
        sessionNotifiedVersion = message
        print(string.format(
            "|cff9cd3ffSanctum:|r a newer version is available: |cffffff78%s|r (you have |cff888888%s|r). Update via CurseForge or Wago.",
            message, ourVersion
        ))
    end
end

-- ---------------------------------------------------------------------------
-- Events
-- ---------------------------------------------------------------------------

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("PLAYER_MONEY")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
ev:RegisterEvent("SKILL_LINES_CHANGED")  -- v0.2.0: professions capture trigger
ev:RegisterEvent("TRADE_SKILL_SHOW")     -- v0.3.1: recipe capture (Alchemy, Cooking, ...)
ev:RegisterEvent("TRADE_SKILL_UPDATE")   -- v0.3.1: recipe learned / list refreshed
ev:RegisterEvent("CRAFT_SHOW")           -- v0.3.1: recipe capture (Enchanting, Beast Training)
ev:RegisterEvent("CRAFT_UPDATE")         -- v0.3.1: craft learned / list refreshed
ev:RegisterEvent("UPDATE_INSTANCE_INFO") -- v0.4.0: raid/dungeon lockout capture
ev:RegisterEvent("PLAYER_UPDATE_RESTING")-- v0.4.0: rested state changes (enter/leave inn)
ev:RegisterEvent("BANKFRAME_OPENED")     -- v0.4.1: bank capture window opens
ev:RegisterEvent("BANKFRAME_CLOSED")     -- v0.4.1: bank capture window closes
ev:RegisterEvent("PLAYERBANKSLOTS_CHANGED") -- v0.4.1: bank slot changed while open
ev:RegisterEvent("MAIL_SHOW")            -- v0.4.2: mailbox capture window opens
ev:RegisterEvent("MAIL_INBOX_UPDATE")    -- v0.4.2: inbox changed while open
ev:RegisterEvent("MAIL_CLOSED")          -- v0.4.2: mailbox capture window closes
ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED") -- v0.4.3: gear equip/unequip
ev:RegisterEvent("PLAYER_LOGOUT")
ev:RegisterEvent("UNIT_AURA")            -- v0.7.17 / WV-D-142: world buff detection
ev:RegisterEvent("CHAT_MSG_ADDON")       -- WV-D-148: peer version gossip receive
ev:RegisterEvent("GROUP_ROSTER_UPDATE")  -- WV-D-148: rebroadcast on party changes
ev:RegisterEvent("GUILD_ROSTER_UPDATE")  -- WV-D-148: rebroadcast on guild changes
ev:SetScript("OnEvent", function(_, event, arg1, arg2, arg3, arg4)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        ApplyDefaults()
        -- v0.7.6 / WV-D-115: re-apply background now that the persisted
        -- setting is available (file-load called ApplyBackground with the
        -- default; ADDON_LOADED is our first chance to honour the operator's
        -- saved choice). v0.7.7 / WV-D-116: on S namespace per WV-B-010.
        if S.ApplyBackground then S.ApplyBackground() end
        RestorePosition()
        -- v0.3.0: apply saved active tab so tab visuals are correct even
        -- before the window is first opened. Avoids the "all three tab
        -- contents visible simultaneously" flash on first Toggle().
        SelectTab(SanctumDB.ui.activeTab or "bags")
        -- WV-D-148: register the addon-comm prefix so incoming CHAT_MSG_ADDON
        -- events for "SanctumVer" reach us. Must be called ONCE, before any
        -- broadcast. Guarded per WV-B-001.
        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
            C_ChatInfo.RegisterAddonMessagePrefix(S.VERSION_PREFIX)
        end
    elseif event == "PLAYER_LOGIN" then
        CaptureCurrent()
        -- v0.7.1 / WV-D-107: auto-scope faction filter to the current
        -- character's faction on every login (per operator ask). Manual
        -- override to "All" via Settings survives only within the
        -- current session -- next login auto-scopes again. If future
        -- operator use wants a persistent "All" that survives logins,
        -- add an "Auto" mode as a 4th radio option and default to it.
        -- UnitFactionGroup returns "Alliance" / "Horde" / "Neutral";
        -- only overwrite when it's a real faction we can filter to
        -- (Neutral pandaren doesn't exist on Classic Era, but guard
        -- anyway).
        if SanctumDB and SanctumDB.ui and UnitFactionGroup then
            local live = UnitFactionGroup("player")
            if live == "Alliance" or live == "Horde" then
                SanctumDB.ui.factionFilter = live
            end
        end
        -- v0.1.9: warm the item cache for all stored items across all
        -- characters so cross-character views (e.g., Yënnëfër looking at
        -- Lishya's bags) can resolve descriptors within a few seconds
        -- for entries captured before v0.1.9.
        WarmItemCache()
        -- v0.4.0: kick a raid-info request so UPDATE_INSTANCE_INFO fires
        -- and CaptureInstances gets the current character's saved raids.
        if RequestRaidInfo then RequestRaidInfo() end
        -- v0.7.17 / WV-D-142: initial world-buff snapshot on login.
        -- UNIT_AURA will fire on every subsequent aura change, but a
        -- session that starts with buffs already active needs the
        -- baseline captured immediately.
        if S.CaptureWorldBuffs then S.CaptureWorldBuffs() end
        RestorePosition()
        print("|cff9cd3ffSanctum:|r loaded. Try |cffffff78/sanctum|r.")
        -- v0.7.14 / WV-D-142: welcome popup moved from PLAYER_LOGIN to
        -- Toggle (first-open) for better UX. See Toggle() above.
        -- Auto-log a fresh items snapshot at session start so the log
        -- always has a recent entry. Delayed 3s (v0.1.5 fix) because
        -- GetItemInfo is asynchronous -- items in a fresh session's bags
        -- aren't cached yet and would produce "[?] [itemID:NNN]" fallbacks.
        local key = CurrentKey()
        if C_Timer and C_Timer.After then
            C_Timer.After(3, function() AppendItemsLog(key, true) end)
        else
            AppendItemsLog(key, true)
        end
        -- WV-D-148: initial version broadcast, delayed 5s so guild roster
        -- has time to populate (GUILD_ROSTER_UPDATE fires after login but
        -- IsInGuild() may not yet report true on some pulls). Belt-and-
        -- suspenders alongside the GROUP/GUILD_ROSTER_UPDATE handlers.
        if C_Timer and C_Timer.After then
            C_Timer.After(5, S.BroadcastVersion)
        else
            S.BroadcastVersion()
        end
    elseif event == "PLAYER_ENTERING_WORLD"
        or event == "BAG_UPDATE_DELAYED"
        or event == "PLAYER_MONEY"
        or event == "PLAYER_LEVEL_UP"
        or event == "ZONE_CHANGED_NEW_AREA"
        or event == "SKILL_LINES_CHANGED"
        or event == "PLAYER_UPDATE_RESTING"
        or event == "PLAYER_EQUIPMENT_CHANGED" then
        -- v0.4.0: PLAYER_UPDATE_RESTING fires when the player enters or leaves
        -- an inn / city -- affects rested XP accumulation rate.
        -- v0.4.3: PLAYER_EQUIPMENT_CHANGED fires when a slot changes; re-
        -- capture picks it up via CaptureEquipped inside CaptureCurrent.
        CaptureCurrent()
    elseif event == "UPDATE_INSTANCE_INFO" then
        -- v0.4.0: async response to RequestRaidInfo(). Capture saved-raid
        -- lockouts and refresh Cooldowns tab if it's active.
        CaptureInstances()
        if RenderCooldowns and SanctumDB and SanctumDB.ui
           and SanctumDB.ui.activeTab == "cooldowns" then
            RenderCooldowns()
        end
    elseif event == "BANKFRAME_OPENED"
        or event == "PLAYERBANKSLOTS_CHANGED" then
        -- v0.4.1: bank content is only readable while the bank window is
        -- open. Capture on open, and re-capture on every slot change so the
        -- snapshot reflects the last state before the operator walks away.
        CaptureBankNow()
        if RenderBags and SanctumDB and SanctumDB.ui
           and SanctumDB.ui.activeTab == "bags" then
            RenderBags()
            if RenderList then RenderList() end  -- roster item counts change too
        end
    elseif event == "BANKFRAME_CLOSED" then
        -- No CaptureBankNow here -- bank APIs are torn down as the frame
        -- closes and would return empty. Captures on OPENED and every
        -- PLAYERBANKSLOTS_CHANGED while open already give us the latest
        -- state. This branch is a marker for future teardown work.
    elseif event == "MAIL_SHOW"
        or event == "MAIL_INBOX_UPDATE" then
        -- v0.4.2: mailbox content is only readable while the mailbox is
        -- open. Same pattern as bank -- capture on show + on every
        -- inbox update; MAIL_CLOSED is a no-op (APIs torn down at close).
        CaptureMailNow()
        if RenderBags and SanctumDB and SanctumDB.ui
           and SanctumDB.ui.activeTab == "bags" then
            RenderBags()
            if RenderList then RenderList() end
        end
    elseif event == "MAIL_CLOSED" then
        -- Marker; no capture (APIs torn down as frame closes).
    elseif event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_UPDATE" then
        -- v0.3.1: recipe list is only readable while the tradeskill window
        -- is open. Capture, then refresh the Crafting tab if it's visible so
        -- the count updates without needing the operator to close/reopen us.
        CaptureRecipes()
        -- v0.6.0 / WV-D-094: same window is also the only chance to read
        -- per-recipe cooldowns for time-gated recipes (Transmutes,
        -- Mooncloth, Salt Shaker, Sharpening Stones). Inlined here (NOT
        -- a `local function CaptureCooldowns`) to stay under Lua 5.1's
        -- 200-local ceiling -- see the design-note block above
        -- CaptureCrafts for the full rationale. WV-B-001 guards on every
        -- API surface; silent no-op on absent APIs.
        if GetTradeSkillLine and GetNumTradeSkills
           and GetTradeSkillInfo and GetTradeSkillCooldown
           and SanctumDB and SanctumDB.characters then
            local cdProf = GetTradeSkillLine()
            if cdProf and cdProf ~= "UNKNOWN" then
                local cdKey = CurrentKey()
                local cdD   = SanctumDB.characters[cdKey]
                if cdD then
                    cdD.cooldowns = cdD.cooldowns or {}
                    local cdNow = time()
                    local cdN = GetNumTradeSkills() or 0
                    for ci = 1, cdN do
                        local cdSkillName, cdDiff = GetTradeSkillInfo(ci)
                        if cdSkillName and cdDiff and cdDiff ~= "header" then
                            local cdSecs = GetTradeSkillCooldown(ci)
                            if cdSecs and cdSecs > 0 then
                                cdD.cooldowns[cdSkillName] = {
                                    readyAt          = cdNow + cdSecs,
                                    sourceProfession = cdProf,
                                }
                            elseif cdD.cooldowns[cdSkillName] then
                                cdD.cooldowns[cdSkillName].readyAt          = 0
                                cdD.cooldowns[cdSkillName].sourceProfession = cdProf
                            end
                        end
                    end
                end
            end
        end
        if RenderCrafting and SanctumDB and SanctumDB.ui
           and SanctumDB.ui.activeTab == "crafting" then
            RenderCrafting()
        end
        -- Also refresh Cooldowns tab if it's visible -- captured cooldowns
        -- should appear immediately, not after tab-flip.
        if RenderCooldowns and SanctumDB and SanctumDB.ui
           and SanctumDB.ui.activeTab == "cooldowns" then
            RenderCooldowns()
        end
    elseif event == "CRAFT_SHOW" or event == "CRAFT_UPDATE" then
        -- v0.3.1: same for Enchanting / Beast Training, which use the
        -- separate Craft API.
        CaptureCrafts()
        if RenderCrafting and SanctumDB and SanctumDB.ui
           and SanctumDB.ui.activeTab == "crafting" then
            RenderCrafting()
        end
    elseif event == "UNIT_AURA" and arg1 == "player" then
        -- v0.7.17 / WV-D-142: world buff detection. UNIT_AURA fires
        -- whenever the player's aura list changes -- capture a fresh
        -- snapshot of world buffs. Cheap (walks 40 buff slots, filters
        -- against a 15-entry table); safe to run on every fire.
        if S.CaptureWorldBuffs then S.CaptureWorldBuffs() end
    elseif event == "GROUP_ROSTER_UPDATE" or event == "GUILD_ROSTER_UPDATE" then
        -- WV-D-148: rebroadcast our version when the guild/party roster
        -- changes (new person online, joined party). Cheap -- one addon
        -- message per channel. Non-addon-users see nothing.
        S.BroadcastVersion()
    elseif event == "CHAT_MSG_ADDON" then
        -- WV-D-148: incoming peer version-check message.
        -- arg1=prefix, arg2=message, arg3=channel, arg4=sender
        S.HandleVersionMessage(arg1, arg2, arg3, arg4)
    elseif event == "PLAYER_LOGOUT" then
        -- Defensive: on some clients, GetMoney() / C_Container may return
        -- torn-down values during logout, which would clobber the live
        -- snapshot captured during play. Skip if reads look untrustworthy.
        local money  = GetMoney()
        local slots0 = GetSlotCount(0)
        if money ~= nil and slots0 and slots0 > 0 then
            CaptureCurrent()
            -- Auto-log a fresh items snapshot at session end so the log's
            -- most recent entry always reflects current bags after every
            -- SavedVariables flush (v0.1.4).
            AppendItemsLog(CurrentKey(), true)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Slash commands
-- ---------------------------------------------------------------------------

SLASH_SANCTUM1 = "/sanctum"
SLASH_SANCTUM2 = "/sc"

SlashCmdList["SANCTUM"] = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "reset" then
        SanctumDB.ui.point         = "CENTER"
        SanctumDB.ui.relativePoint = "CENTER"
        SanctumDB.ui.x             = 0
        SanctumDB.ui.y             = 0
        RestorePosition()
        print("|cff9cd3ffSanctum:|r window reset.")
    elseif msg == "debug" then
        print("|cff9cd3ffSanctum debug (raw SanctumDB.characters):|r")
        local anyChars = false
        for key, ch in pairs(SanctumDB.characters or {}) do
            anyChars = true
            local totalItems = 0
            for _, bag in pairs(ch.bags or {}) do totalItems = totalItems + #bag end
            local loc = FormatLocation(ch.zone, ch.subZone, ch.parentZone)
            local profCount = #(ch.professions or {})
            print(string.format(
                "  %s: class=%s level=%d gold=%d items=%d profs=%d loc=%s age=%s",
                key,
                tostring(ch.class),
                ch.level or 0,
                ch.gold or 0,
                totalItems,
                profCount,
                loc ~= "" and loc or "-",
                S.FormatAge(ch.updatedAt)
            ))
        end
        if not anyChars then
            print("  (no characters stored yet)")
        end
    elseif msg == "recapture" then
        CaptureCurrent()
        print("|cff9cd3ffSanctum:|r current character re-captured.")

    elseif msg == "wbtest" then
        -- v0.7.17 / WV-D-142: diagnostic -- inject a fake Rallying Cry
        -- world buff into the current character with 2-hour expiration.
        -- Lets the operator verify the Cooldowns-tab display without
        -- waiting for a real head turn-in. Overwrites any existing
        -- record for the same spell ID on the current character. Fake
        -- entry gets wiped on next real UNIT_AURA fire (CaptureWorldBuffs
        -- rebuilds from scratch), so no cleanup needed.
        local key = CurrentKey and CurrentKey()
        if not key then
            print("|cff9cd3ffSanctum:|r no current character key.")
            return
        end
        SanctumDB.characters = SanctumDB.characters or {}
        SanctumDB.characters[key] = SanctumDB.characters[key] or {}
        SanctumDB.characters[key].worldBuffs = SanctumDB.characters[key].worldBuffs or {}
        SanctumDB.characters[key].worldBuffs[22888] = {
            name      = "Rallying Cry of the Dragonslayer",
            icon      = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
            expiresAt = time() + 7200,   -- +2h
        }
        print("|cff9cd3ffSanctum:|r injected fake Rallying Cry (2h) on |cffffff78" .. key .. "|r. Open Cooldowns tab to verify. Will be overwritten by next UNIT_AURA fire.")
        if RenderCooldowns then RenderCooldowns() end

    elseif msg == "wbscan" then
        -- WV-D-142 follow-up: WV-B-008 diagnostic for the world-buff
        -- capture path. Dumps every buff on "player" with all return
        -- positions and their types. Purpose: identify (a) which
        -- position `spellId` actually sits at on Classic Era 1.15.x's
        -- UnitBuff signature (S.CaptureWorldBuffs assumes position 10;
        -- if wrong, WORLD_BUFF_IDS never matches anything); (b) verify
        -- the spellIDs in S.WORLD_BUFF_IDS actually correspond to the
        -- live buff on the operator's bar. Cross-checked against the
        -- known-world-buff list at emit time.
        if not UnitBuff then
            print("|cff9cd3ffSanctum:|r wbscan: UnitBuff unavailable")
            return
        end
        print("|cff9cd3ffSanctum:|r wbscan: dumping all buffs on player. World-buff hits flagged [MATCH].")
        -- Also write structured output to SanctumDB.debug.wbscan for
        -- post-session retrieval via SavedVariables (cleaner than
        -- screenshotting hundreds of chat lines).
        SanctumDB.debug = SanctumDB.debug or {}
        SanctumDB.debug.wbscan = {
            capturedAt = time(),
            capturedAtLocal = date("%Y-%m-%d %H:%M:%S"),
            player = UnitName("player"),
            buffs = {},
        }
        for i = 1, 40 do
            local results = { UnitBuff("player", i) }
            if not results[1] then break end
            -- Try positions 10 and 11 for spellId (Retail vs legacy-Vanilla layouts)
            local id10 = tonumber(results[10])
            local id11 = tonumber(results[11])
            local matchTag = ""
            local matchNote = nil
            if id10 and S.WORLD_BUFF_IDS and S.WORLD_BUFF_IDS[id10] then
                matchTag = " |cff00ff00[MATCH pos10 -> " .. S.WORLD_BUFF_IDS[id10] .. "]|r"
                matchNote = "pos10=" .. S.WORLD_BUFF_IDS[id10]
            elseif id11 and S.WORLD_BUFF_IDS and S.WORLD_BUFF_IDS[id11] then
                matchTag = " |cff00ff00[MATCH pos11 -> " .. S.WORLD_BUFF_IDS[id11] .. "]|r"
                matchNote = "pos11=" .. S.WORLD_BUFF_IDS[id11]
            end
            print(string.format("|cffffff00buff #%d|r name=%s (total returns=%d)%s",
                i, tostring(results[1]), #results, matchTag))
            -- Persist per-buff structured data
            local buffData = {
                index = i,
                totalReturns = #results,
                match = matchNote,
                positions = {},
            }
            for j = 1, #results do
                local v = results[j]
                local vstr = tostring(v)
                if #vstr > 60 then vstr = vstr:sub(1, 57) .. "..." end
                print(string.format("    [%d] (%s) %s", j, type(v), vstr))
                buffData.positions[j] = { type = type(v), value = vstr }
            end
            table.insert(SanctumDB.debug.wbscan.buffs, buffData)
        end
        print("|cff9cd3ffSanctum:|r wbscan: done. Look for known world-buff names and note their `spellId` position.")
        print("|cff9cd3ffSanctum:|r Structured output persisted to SanctumDB.debug.wbscan -- run |cffffff78/reload|r to flush to disk.")

    elseif msg:sub(1, 5) == "items" then
        -- /sanctum items          -> current character
        -- /sanctum items <name>   -> character whose name or key contains <name> (case-insensitive)
        local arg = msg:sub(6):gsub("^%s+", ""):gsub("%s+$", "")
        local currentKey = CurrentKey()
        local targetKey

        if arg == "" then
            targetKey = currentKey
        else
            for key, ch in pairs(SanctumDB.characters or {}) do
                local nameMatch = ch.name and ch.name:lower():find(arg, 1, true)
                local keyMatch  = key:lower():find(arg, 1, true)
                if nameMatch or keyMatch then
                    targetKey = key
                    break
                end
            end
        end

        if not targetKey or not (SanctumDB.characters or {})[targetKey] then
            print("|cff9cd3ffSanctum:|r no character matches |cffffff78" .. (arg ~= "" and arg or "<current>") .. "|r")
            return
        end

        -- Build the log entry (also appends to SanctumItemsLog) and get the
        -- flat list back so we can render chat with clickable item links.
        local flat = AppendItemsLog(targetKey, targetKey == currentKey) or {}

        print(string.format("|cff9cd3ffSanctum items: %s -- %d items sorted by type|r", targetKey, #flat))
        if #flat == 0 then
            print("  (no items)")
        else
            for _, it in ipairs(flat) do
                local parts = {}
                if it.type ~= "" then table.insert(parts, it.type) end
                if it.subType ~= "" and it.subType ~= it.type then
                    table.insert(parts, it.subType)
                end
                if it.slot ~= "" then table.insert(parts, it.slot) end
                local descriptor = table.concat(parts, " / ")
                local suffix = (it.count > 1) and (" x" .. it.count) or ""
                print(string.format("  [%s] %s%s", descriptor, (it.link or it.name), suffix))
            end
        end

    elseif msg == "professions" or msg == "prof" or msg:sub(1, 12) == "professions " or msg:sub(1, 5) == "prof " then
        -- /sanctum professions           -> dump all characters
        -- /sanctum professions <name>    -> dump one character (substring, case-insensitive)
        local arg
        if msg:sub(1, 12) == "professions " then arg = msg:sub(13):gsub("^%s+", ""):gsub("%s+$", "")
        elseif msg:sub(1, 5) == "prof " then     arg = msg:sub(6):gsub("^%s+", ""):gsub("%s+$", "")
        else                                     arg = ""
        end

        -- Collect target characters
        local targets = {}
        if arg == "" then
            for key, ch in pairs(SanctumDB.characters or {}) do
                table.insert(targets, { key = key, ch = ch })
            end
        else
            for key, ch in pairs(SanctumDB.characters or {}) do
                local nameMatch = ch.name and ch.name:lower():find(arg, 1, true)
                local keyMatch  = key:lower():find(arg, 1, true)
                if nameMatch or keyMatch then
                    table.insert(targets, { key = key, ch = ch })
                end
            end
        end

        if #targets == 0 then
            print("|cff9cd3ffSanctum:|r no character matches |cffffff78" .. (arg ~= "" and arg or "<any>") .. "|r")
            return
        end

        -- Sort like the roster (v0.3.0): operator-configurable via Settings tab.
        local sortFn = GetRosterSortFn()
        table.sort(targets, function(x, y) return sortFn(x.ch, y.ch) end)

        for _, t in ipairs(targets) do
            local ch = t.ch
            local classColor = RAID_CLASS_COLORS and RAID_CLASS_COLORS[ch.class]
            local cstr = (classColor and classColor.colorStr) or "ffffffff"
            local nameColored = string.format("|c%s%s|r", cstr, ch.name or "?")
            local profs = ch.professions or {}
            print(string.format("|cff9cd3ffSanctum professions:|r %s [%s] -- %d",
                nameColored, tostring(ch.class), #profs))
            if #profs == 0 then
                print("  (none captured; log in on this character or open a tradeskill window to trigger capture)")
            else
                for _, p in ipairs(profs) do
                    print(string.format("  %s: %d/%d",
                        p.name or "?", p.rank or 0, p.maxRank or 0))
                end
            end
        end

    elseif msg == "where" then
        -- Diagnostic: dump all four location APIs raw, to see what each
        -- returns on Classic Era 1.15.x at the current spot.
        print("|cff9cd3ffSanctum where (raw location APIs):|r")
        local function safe(fn) if fn then return tostring(fn() or "") else return "(nil)" end end
        print("  GetZoneText:         " .. safe(GetZoneText))
        print("  GetRealZoneText:     " .. safe(GetRealZoneText))
        print("  GetSubZoneText:      " .. safe(GetSubZoneText))
        print("  GetMinimapZoneText:  " .. safe(GetMinimapZoneText))
        print("  C_Map parent zone:   " .. GetParentZone())
        print("  FormatLocation returns: |cffffff78"
              .. FormatLocation(
                  (GetZoneText and GetZoneText()) or "",
                  (GetSubZoneText and GetSubZoneText()) or "",
                  GetParentZone())
              .. "|r")

    elseif msg == "log" or msg:sub(1, 4) == "log " then
        local arg = msg:sub(4):gsub("^%s+", ""):gsub("%s+$", "")
        if arg == "clear" then
            SanctumItemsLog = {}
            print("|cff9cd3ffSanctum:|r items log cleared.")
        else
            local n = tonumber(arg) or 1
            local total = #SanctumItemsLog
            if total == 0 then
                print("|cff9cd3ffSanctum:|r items log is empty. Run |cffffff78/sanctum items|r first.")
                return
            end
            n = math.min(n, total)
            print(string.format("|cff9cd3ffSanctum items log:|r showing last %d of %d entries", n, total))
            for i = total - n + 1, total do
                local entry = SanctumItemsLog[i]
                if entry then
                    print(string.format("--- [%s] %s ---", entry.timestampStr or "?", entry.header or entry.character or "?"))
                    for _, line in ipairs(entry.lines or {}) do print(line) end
                end
            end
            print(string.format("|cff9cd3ffSanctum:|r log file on disk (after /reload): %s",
                "|cffffff78_classic_era_\\WTF\\Account\\<name>\\SavedVariables\\Sanctum.lua|r"))
        end

    elseif msg == "help" or msg == "?" then
        -- v0.7.11 / WV-D-134: single-source help. Kept close to the branches
        -- above so adding a new subcommand also means adding a line here --
        -- if it drifts, the "unknown command" fallback below at least sends
        -- the user to this list. Colors: subcommand names in |cffffff78
        -- (Sanctum's standard highlight yellow used elsewhere in chat), the
        -- Sanctum brand prefix in the same blue as every other chat print,
        -- the two tip lines in muted gray so they read as parenthetical.
        --
        -- v0.7.11: dropped the hand-padded column-alignment attempt (v0.7.10)
        -- in favor of a "--" separator between command and description. Chat
        -- uses Friz Quadrata, a proportional font, so no amount of ASCII
        -- padding can make the description column line up across rows with
        -- variable-width command names. "--" reads as an em-dash and gives
        -- the eye an anchor per line without the columns pretending to
        -- align. Console output stays ASCII per CLAUDE.md.
        print("|cff9cd3ffSanctum commands:|r")
        print("  |cffffff78/sanctum|r or |cffffff78/sc|r -- toggle the window")
        print("  |cffffff78/sanctum reset|r -- re-center the window")
        print("  |cffffff78/sanctum recapture|r -- force capture of the current character")
        print("  |cffffff78/sanctum debug|r -- dump stored roster to chat")
        print("  |cffffff78/sanctum where|r -- dump raw location APIs (diagnostic)")
        print("  |cffffff78/sanctum items [name]|r -- dump items sorted by type")
        print("  |cffffff78/sanctum log [N|clear]|r -- print last N log entries; 'clear' resets")
        print("  |cffffff78/sanctum professions [name]|r -- dump professions (alias |cffffff78prof|r)")
        print("  |cffffff78/sanctum wbtest|r -- inject a fake world buff for display testing (v0.7.17)")
        print("  |cffffff78/sanctum wbscan|r -- diagnostic dump of every buff on player with all positional returns (v1.0.1)")
        print("  |cffffff78/sanctum help|r -- show this help")
        print("|cff888888Tip: right-click a character in Bags to remove it.|r")
        print("|cff888888Tip: Escape closes the window.|r")

    elseif msg == "" then
        Toggle()

    else
        -- v0.7.10 / WV-D-134: unknown-command fallback -- catches typos
        -- ("/sanctum debgu") and points at the help text so the user
        -- doesn't have to guess or read the source.
        print("|cff9cd3ffSanctum:|r unknown command '|cffffff78" .. msg
              .. "|r'. Type |cffffff78/sanctum help|r for the command list.")
    end
end
