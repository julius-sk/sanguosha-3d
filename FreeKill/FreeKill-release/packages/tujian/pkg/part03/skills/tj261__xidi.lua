-- General: tj261__sunlingluan (孙翎鸾)  Skill: 盻睇
-- adapted from tenyear/pkg/tenyear_sp/skills/pandi.lua

local tj261__xidi = fk.CreateSkill {
  name = "tj261__xidi",
}

Fk:loadTranslationTable{
  ["tj261__xidi"] = "盻睇",
  [":tj261__xidi"] = "出牌阶段，你可以选择一名本回合未造成过伤害的其他角色，你此阶段使用的下一张牌，视为该角色使用。",

  ["#tj261__xidi"] = "盻睇：选择一名其他角色，你的下一张牌视为由该角色使用",
  ["#tj261__xidi-use"] = "盻睇：选择一张牌并选择目标，视为由 %dest 使用",
}

tj261__xidi:addEffect("active", {
  anim_type = "control",
  prompt = "#tj261__xidi",
  can_use = function(self, player)
    return player:getMark("tj261__xidi_prohibit-phase") == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:getMark("tj261__xidi_damaged-turn") == 0
  end,
  target_num = 1,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local params = { ---@type AskToUseCardParams
      skill_name = tj261__xidi.name,
      pattern = ".",
      prompt = "#tj261__xidi-use::" .. target.id,
      cancelable = true,
      extra_data = {
        bypass_times = true,--FIXME：使用【酒】有次数限制！！
        fix_user = target.id,
        not_passive = true
      }
    }
    local use = room:askToUseCard(player, params)
    if use then
      use.from = target
      room:useCard(use)
    else
      room:setPlayerMark(player, "tj261__xidi_prohibit-phase", 2)
    end
  end,
})

tj261__xidi:addAcquireEffect(function (self, player, is_start)
  if not is_start and player.room.current == player then
    local room = player.room
    room.logic:getActualDamageEvents(1, function (e)
      local damage = e.data
      if damage.from and not damage.from.dead then
        room:setPlayerMark(damage.from, "tj261__xidi_damaged-turn", 1)
      end
    end, Player.HistoryTurn)
  end
end)

tj261__xidi:addEffect(fk.Damage, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("tj261__xidi_damaged-turn") == 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "tj261__xidi_damaged-turn", 1)
  end,
})

tj261__xidi:addEffect(fk.StartPlayCard, {
  can_refresh = function(self, event, target, player, data)
    return player == target and player:getMark("tj261__xidi_prohibit-phase") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "tj261__xidi_prohibit-phase", 1)
  end,
})

-- AI：盻睇使用的牌无次数限制。手里有【杀】但本阶段已不能再出时发动，优先让队友当“使用者”。
tj261__xidi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local stuck = table.find(player:getCardIds("h"), function(id)
      local c = Fk:getCardById(id)
      return c.trueName == "slash" and not player:canUse(c)
    end)
    if not stuck then return end
    local targets = ai:getEnabledTargets()
    local to = table.find(targets, function(p) return ai:isFriend(p) end) or targets[1]
    if not to or not table.find(ai.room.alive_players, function(p) return ai:isEnemy(p) end) then return end
    return { {}, { to } }, 150
  end,
})

return tj261__xidi
