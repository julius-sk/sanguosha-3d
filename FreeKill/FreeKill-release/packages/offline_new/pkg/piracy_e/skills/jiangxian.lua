
local jiangxian = fk.CreateSkill {
  name = "ofl__jiangxian",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__jiangxian"] = "将贤",
  [":ofl__jiangxian"] = "限定技，出牌阶段，你可以令因〖连捷〗获得的牌本回合造成的伤害+X（X为你本回合造成伤害次数，至多为5）。"..
  "若如此做，本回合结束后，你失去〖连捷〗或〖朝镇〗。",

  ["#ofl__jiangxian"] = "将贤：令你本回合使用“连捷”牌伤害+1，回合结束时失去“连捷”或“朝镇”！",
  ["@@ofl__jiangxian-turn"] = "将贤",
  ["#ofl__jiangxian-lose"] = "将贤：选择失去的技能",

  ["$ofl__jiangxian1"] = "沙场百战，忆龙城飞将，万骑长驱玉门关！",
  ["$ofl__jiangxian2"] = "士有其心，饲鹿非射，当止天下倒悬！",
}

jiangxian:addEffect("active", {
  anim_type = "special",
  prompt = "#ofl__jiangxian",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(jiangxian.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    room:setPlayerMark(effect.from, "@@ofl__jiangxian-turn", 1)
  end,
})

jiangxian:addEffect(fk.DamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:getMark("@@ofl__jiangxian-turn") > 0 and data.card then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        local use = use_event.data
        if use.extra_data and use.extra_data.ofl__jiangxian == player then
          local n = #player.room.logic:getActualDamageEvents(5, function (e)
            return e.data.from == player
          end, Player.HistoryTurn)
          if n > 0 then
            event:setCostData(self, { choice = n })
            return true
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    player:broadcastSkillInvoke(jiangxian.name)
    player.room:notifySkillInvoked(player, self.name, "offensive")
    data:changeDamage(event:getCostData(self).choice)
  end,
})

jiangxian:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@@ofl__jiangxian-turn") > 0 and
      data.card.is_damage_card and data.card:getMark("@@ofl__lianjie-inhand-turn") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.ofl__jiangxian = player
  end,
})

jiangxian:addEffect(fk.TurnEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiangxian.name) and player:getMark("@@ofl__jiangxian-turn") > 0 and
      (player:hasSkill("ofl__lianjie", true) or player:hasSkill("ofl__chaozhen", true))
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(jiangxian.name)
    room:notifySkillInvoked(player, self.name, "negative")
    local choices = table.filter({ "ofl__lianjie", "ofl__chaozhen" }, function (s)
      return player:hasSkill(s, true)
    end)
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = jiangxian.name,
      prompt = "#ofl__jiangxian-lose",
    })
    room:handleAddLoseSkills(player, "-"..choice)
  end,
})

return jiangxian
