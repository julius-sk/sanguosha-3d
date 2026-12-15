
local wuhui = fk.CreateSkill {
  name = "ofl__wuhui",
  tags = { Skill.Permanent, Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__wuhui"] = "无回",
  [":ofl__wuhui"] = "持恒技，限定技，你重新获得游戏开始时因〖潜龙〗获得的技能，且这些技能改为限定技。"..
  "你使用牌无次数限制，你失去所有这些技能时，你死亡。",
}

wuhui:addEffect(fk.EventAcquireSkill, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(wuhui.name) and
      data.skill:getSkeleton() == wuhui and
      player:usedSkillTimes(wuhui.name, Player.HistoryGame) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, player:getTableMark("ofl__qianlong"))
    for _, s in ipairs(player:getTableMark("ofl__qianlong")) do
      player:clearSkillHistory(s, Player.HistoryGame)
    end
  end,
})

wuhui:addEffect(fk.EventLoseSkill, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(wuhui.name) and
      not table.find(player:getTableMark("ofl__qianlong"), function (s)
        return player:hasSkill(s, true)
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(wuhui.name)
    room:notifySkillInvoked(player, self.name, "negative")
    room:killPlayer({ who = player })
  end,
})

wuhui:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:hasSkill(wuhui.name) and card
  end,
})

wuhui:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return from:getMark("ofl__qianlong") ~= 0 and skill:isPlayerSkill(from) and not skill.is_delay_effect and
      from:usedSkillTimes(wuhui.name, Player.HistoryGame) > 0 and
      table.contains(from:getTableMark("ofl__qianlong"), skill:getSkeleton().name) and
      from:usedSkillTimes(skill:getSkeleton().name, Player.HistoryGame) > 0
  end,
})

return wuhui
