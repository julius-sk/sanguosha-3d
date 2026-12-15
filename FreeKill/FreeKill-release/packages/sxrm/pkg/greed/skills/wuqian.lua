
local wuqian = fk.CreateSkill {
  name = "sx__wuqian",
  related_skills = { "wushuang" },
}

Fk:loadTranslationTable{
  ["sx__wuqian"] = "无前",
  [":sx__wuqian"] = "出牌阶段，你可以弃2枚“暴怒”并选择一名此回合内未以此法选择过的其他角色，你于此回合内拥有〖无双〗且其防具技能于此回合内无效。",
}

wuqian:addEffect("active", {
  anim_type = "offensive",
  prompt = "#wuqian",
  can_use = function(self, player)
    return player:getMark("@baonu") > 1 or
      (player:hasSkill("shinie") and player:usedSkillTimes("shinie", Player.HistoryTurn) == 0 and
      table.find(Fk:currentRoom().alive_players, function (p)
        return p ~= player and p.maxHp >= 2
      end))
  end,
  card_num = 0,
  target_num = 1,
  target_filter = function(self, player, to_select, selected)
    return #selected < 1 and to_select ~= player and to_select:getMark("@@wuqian-turn") == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if player:hasSkill("shinie") and player:usedSkillTimes("shinie", Player.HistoryTurn) == 0 then
      local targets = table.filter(room:getOtherPlayers(player, false), function (p)
        return p.maxHp >= 2
      end)
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = "shinie",
        prompt = "#shinie-choose:::2",
        cancelable = player:getMark("@baonu") >= 2,
      })
      if #to > 0 then
        player:addSkillUseHistory("shinie", 1)
        player:broadcastSkillInvoke("shinie")
        room:notifySkillInvoked(player, "shinie", "offensive")
        room:changeMaxHp(to[1], -2)
      else
        room:removePlayerMark(player, "@baonu", 2)
      end
    else
      room:removePlayerMark(player, "@baonu", 2)
    end
    if not target.dead then
      room:addPlayerMark(target, "@@wuqian-turn")
      room:addPlayerMark(target, MarkEnum.MarkArmorNullified)
    end
    if not player.dead then
      room:handleAddLoseSkills(player, "wushuang")
    end
  end
})

wuqian:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player:usedSkillTimes(wuqian.name) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "-wushuang")
    for _, p in ipairs(room.alive_players) do
      if p:getMark("@@wuqian-turn") > 0 then
        room:removePlayerMark(p, MarkEnum.MarkArmorNullified)
      end
    end
  end,
})

return wuqian
