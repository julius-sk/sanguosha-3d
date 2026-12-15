-- General: 关樾 (tj176__guanyue) / Skill: 奋恚 (tj176__fenhui)
-- adapted from tenyear/pkg/tenyear_huicui/skills/fenhui.lua (FreeKill community package, GPL-3.0)
local tj176__fenhui = fk.CreateSkill {
  name = "tj176__fenhui",
  tags = { Skill.Limited },
  related_skills = { "tj176__xingmen" },
}

Fk:loadTranslationTable{
  ["tj176__fenhui"] = "奋恚",
  [":tj176__fenhui"] = "限定技，出牌阶段，你可以令一名角色获得X枚“恨”，然后你摸X张牌（X为本局游戏你对其使用过牌的次数且至多为5）。当其受到伤害时，若其有“恨”，你弃1枚“恨”，令此伤害+1。每局游戏限一次，当其脱离濒死状态或死亡时，若其有“恨”，你减1点体力上限，将“守执”改为非锁定技，获得技能“兴门”。",

  ["#tj176__fenhui"] = "奋恚：令一名角色获得“恨”标记，你摸等量牌",
  ["tj176__fenhui_count"] = "奋恚 %arg",
  ["@tj176__fenhui_hatred"] = "恨",

}

tj176__fenhui:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj176__fenhui",
  target_tip = function(self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if not selectable then return end
    local n = player:getTableMark("tj176__fenhui_count")[tostring(to_select.id)] or 0
    return { {content = "tj176__fenhui_count:::"..math.min(n, 5), type = "normal"} }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(tj176__fenhui.name, Player.HistoryGame) == 0 and
      player:getMark("tj176__fenhui_count") ~= 0
  end,
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and
      player:getTableMark("tj176__fenhui_count")[tostring(to_select.id)] ~= nil
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local n = math.min(player:getTableMark("tj176__fenhui_count")[tostring(target.id)], 5)
    room:setPlayerMark(target, "@tj176__fenhui_hatred", n)
    room:addTableMark(player, "tj176__fenhui_target", target.id)
    for _, p in ipairs(room.alive_players) do
      room:setPlayerMark(p, "tj176__fenhui_count", 0)
    end
    player:drawCards(n, tj176__fenhui.name)
  end,
})

tj176__fenhui:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player == target and player:getMark("@tj176__fenhui_hatred") > 0
  end,
  on_use = function (self, event, target, player, data)
    player.room:removePlayerMark(player, "@tj176__fenhui_hatred")
    data:changeDamage(1)
  end,
})

local spec = {
  anim_type = "special",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return table.contains(player:getTableMark("tj176__fenhui_target"), target.id) and target:getMark("@tj176__fenhui_hatred") > 0 and
      not player.dead and player:getMark("tj176__fenhui_changed") == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj176__fenhui_changed", 1) -- 每局游戏限一次
    room:changeMaxHp(player, -1)
    if player.dead then return false end
    if player:hasSkill("tj176__shouzhi", true) then
      room:handleAddLoseSkills(player, "-tj176__shouzhi|tj176__shouzhiEX", nil, false, true)
    end
    room:handleAddLoseSkills(player, "tj176__xingmen")
  end,
}
tj176__fenhui:addEffect(fk.Death, spec)
tj176__fenhui:addEffect(fk.AfterDying, spec)

tj176__fenhui:addEffect(fk.TargetSpecified, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj176__fenhui.name, true) and
      not data.to.dead and
      player:usedSkillTimes(tj176__fenhui.name, Player.HistoryGame) == 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark("tj176__fenhui_count")
    mark[tostring(data.to.id)] = (mark[tostring(data.to.id)] or 0) + 1
    room:setPlayerMark(player, "tj176__fenhui_count", mark)
  end,
})

tj176__fenhui:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    local mark = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      local use = e.data
      if use.from == player then
        for _, p in ipairs(use.tos) do
          mark[tostring(p.id)] = (mark[tostring(p.id)] or 0) + 1
        end
      end
    end, Player.HistoryGame)
    room:setPlayerMark(player, "tj176__fenhui_count", mark)
  end
end)

-- AI：限定技。对敌人中「使用过牌次数」最多者发动；次数≥3，或≥2 且自己体力≤2 时才用
tj176__fenhui:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 9,
  think = function(self, ai)
    local count = ai.player:getTableMark("tj176__fenhui_count")
    local best, best_n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local n = math.min(count[tostring(p.id)] or 0, 5)
      if ai:isEnemy(p) and n > best_n then best, best_n = p, n end
    end
    if best and (best_n >= 3 or (best_n >= 2 and ai.player.hp <= 2)) then
      return { {}, { best } }, 100 * best_n
    end
  end,
})

return tj176__fenhui
