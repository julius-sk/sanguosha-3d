-- SPDX-License-Identifier: GPL-3.0-or-later
--
-- sgs4v4_rule: the mode's rule skill (GameMode.rule). It is only added to
-- rooms that run sgs4v4_mode, so none of these effects is `global`.
--
-- Death timeline in the engine (ltk/server/events/death.lua) and where this
-- skill hooks in:
--   fk.BeforeGameOverJudge  -> reveal victim + killer, decide swap, use quota
--   fk.GameOverJudge        -> (engine game_rule) mode:getWinner(victim)
--   fk.Death
--   fk.BuryVictim           -> (engine game_rule) bury + mode reward
--   fk.Deathed              -> announce "out", or schedule the forced swap

local C = require "packages.sgs4v4.core"

local rule = fk.CreateSkill{
  name = "sgs4v4_rule",
}

local function isVictim(self, event, target, player, data)
  return target == player
end

rule:addEffect(fk.BeforeGameOverJudge, {
  priority = 0,
  can_trigger = isVictim,
  on_trigger = function(self, event, target, player, data)
    C.onDeathDecide(player.room, player, data.killer)
  end,
})

rule:addEffect(fk.Deathed, {
  -- lower than everything else: other "after death" effects resolve first
  priority = -1,
  can_trigger = isVictim,
  on_trigger = function(self, event, target, player, data)
    C.onDeathed(player.room, player)
  end,
})

-- Safety net for swaps whose anchor event was shut down before it could exit.
rule:addEffect(fk.TurnEnd, {
  can_refresh = isVictim,
  on_refresh = function(self, event, target, player, data)
    C.flushPendingSwaps(player.room)
  end,
})

return rule
