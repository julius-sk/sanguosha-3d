-- SPDX-License-Identifier: GPL-3.0-or-later

Fk:loadTranslationTable({
  ["sgs4v4"] = "4v4 Identity",
  ["sgs4v4_mode"] = "4v4 Identity Battle",
  ["sgs4v4_rule"] = "4v4 rule",
  [":sgs4v4_mode"] = [========================================[
# 4v4 Identity Battle

___

Exactly 8 players. **Lord + 3 Loyalists** (team A) fight **Renegade + 3 Rebels** (team B); the Renegade is simply team B's leader.

- Roles are dealt at random, but never with a whole team in 4 consecutive seats. Seat 1 is a random player, not necessarily the Lord. The two leaders (Lord and Renegade) are public and both get +1 HP.
- Everybody picks **two** generals: one in play, one secret backup. The Lord and the Renegade are each shown 3 lord generals + 4 others and pick 2 (at most 1 lord general); both pick first, at the same time, and the lord skills work for the Renegade too. Their generals in play are then made public and everybody else picks 2 of 5 (fewer if not enough generals are installed).
- When a general dies, the victim's role is revealed, and so is the killer's.
- **Forced swap**: if the victim still has a backup and the team has swap quota left (2 per team per game, shown top-left), the backup comes on: all cards, marks and skills of the dead general are removed, the new general enters at full HP in the same seat and draws 4 cards. Dying in your own turn ends that turn. Otherwise the player is out.
- Killing a player of the **other** team (X = difference between the two teams' numbers of players still in the game, counted after the death): your team has fewer players: draw 2+X; equal: draw 2; more: draw max(2-X, 0).
- Killing a teammate: no reward; a leader (Lord or Renegade) who kills a teammate discards all his cards.
- Only a leader may surrender; his team loses at once.
- The Lord out of the game: team B wins. The Renegade out: team A wins.

Everything else follows the standard role mode.
]========================================],

  ["sgs4v4_team_A"] = "Lord side",
  ["sgs4v4_team_B"] = "Rebel side",
  ["@sgs4v4_quota_a"] = "Lord side swaps",
  ["@sgs4v4_quota_b"] = "Rebel side swaps",
  ["@[sgs4v4_general]sgs4v4_backup"] = "Backup",
  ["@sgs4v4_fallen"] = "Fallen",

  ["sgs4v4_choose_main"] = "Choose general in play",
  ["#sgs4v4-choose-main"] = "Choose the general that starts in play (the other one is your backup)",
  ["#sgs4v4-choose-lord"] = "Choose 2 generals (the first ones are lord generals: at most 1 of them)",
  ["#sgs4v4-choose-generals"] = "Choose 2 generals (one in play, one backup)",

  ["#Sgs4v4NeedEight"] = "4v4 Identity Battle needs exactly 8 players",
  ["#Sgs4v4FewGenerals"] = "Not enough generals: only %arg candidates each (rule says %arg2)",
  ["#Sgs4v4LeaderGeneral"] = "%arg2 %from plays %arg",
  ["#Sgs4v4RevealRole"] = "%from reveals the role: %arg",
  ["#Sgs4v4QuotaUsed"] = "%from will bring on the backup general; %arg swaps left: %arg2",
  ["#Sgs4v4Swap"] = "%from: %arg died, backup general %arg2 comes on",
  ["#Sgs4v4Out"] = "%from has no backup general and is out",
  ["#Sgs4v4OutNoQuota"] = "%from's team has no swap left; %from is out",
  ["#Sgs4v4KillReward"] = "%from killed an enemy: players in the game (own:other) %arg, draws %arg2 cards",
  ["#Sgs4v4KillTeammate"] = "Leader %from killed teammate %to and discards all his cards",
  ["sgs4v4 leader surrender"] = "You are a leader: surrendering makes your whole team lose",
  ["sgs4v4 only leader surrender"] = "Only a leader (Lord or Renegade) may surrender",
  ["sgs4v4_swap"] = "Swap",
}, "en_US")
