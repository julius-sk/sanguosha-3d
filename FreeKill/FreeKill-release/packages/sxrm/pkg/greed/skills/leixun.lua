
local leixun = fk.CreateSkill {
  name = "leixun",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["leixun"] = "累勋",
  [":leixun"] = "限定技，结束阶段，你可以将你本局游戏出牌阶段使用【杀】的次数上限改为你本回合使用的【杀】数。",

  ["#leixun-invoke"] = "累勋：是否将出【杀】次数改为%arg？",
}

leixun:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(leixun.name) and player.phase == Player.Finish and
      player:usedSkillTimes(leixun.name, Player.HistoryGame) == 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local n = #room.logic:getEventsOfScope(GameEvent.UseCard, 999, function (e)
      return e.data.from == player and e.data.card.trueName == "slash"
    end, Player.HistoryTurn)
    if room:askToSkillInvoke(player, {
      skill_name = leixun.name,
      prompt = "#leixun-invoke:::"..n,
    }) then
      event:setCostData(self, { choice = n })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local n = event:getCostData(self).choice
    player.room:setPlayerMark(player, leixun.name, tostring(n))
  end,
})

leixun:addEffect("targetmod", {
  residue_func = function (self, player, skill, scope, card, to)
    if player:getMark(leixun.name) ~= 0 and card and card.trueName == "slash" then
      local n = tonumber(player:getMark(leixun.name))
      return n - 1
    end
  end,
})

return leixun
