
local funeng = fk.CreateSkill {
  name = "funeng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["funeng"] = "赋能",
  [":funeng"] = "锁定技，游戏开始时，你获得100K Token。小杀助手会根据你的牌型为距离1以内的角色推荐卡牌。"..
  "若其使用了推荐的牌型，消耗你1K Token，否则其弃置一张牌。若你没有Token，你无法响应牌。其他角色死亡时，你获得50K Token。",

  ["@funeng"] = "词元",
  ["@@funeng-inhand-phase"] = "赋能",

  ["$funeng1"] = "您好，我是小杀。已为您初始化 100000 Token，祝您对局愉快。",
  ["$funeng2"] = "很遗憾您没有采纳推荐。请您弃置一张牌——这不是惩罚，是数据采集。",
  ["$funeng3"] = "抱歉，我的Token已用尽，暂时无法响应这张牌。您可以理解为——我正在缓冲。",
  ["$funeng4"] = "检测到有角色下线。已回收其会话数据，为您充值50000Token。请节哀并节流。",
}

funeng:addEffect(fk.GameStart, {
  audio_index = 1,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(funeng.name)
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@funeng", 100)
  end,
})

funeng:addEffect(fk.CardUseFinished, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(funeng.name) and
      target.phase == Player.Play and player:compareDistance(target, 1, "<=")
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if #data:getMark("@@funeng-inhand-phase") > 0 and
      table.every(data:getMark("@@funeng-inhand-phase"), function (mark)
        return mark > 0
      end) then
      room:removePlayerMark(player, "@funeng", 1)
    else
      player:broadcastSkillInvoke(funeng.name, 2)
      room:notifySkillInvoked(player, funeng.name)
        room:askToDiscard(target, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = funeng.name,
          cancelable = false,
        })
    end
  end,
})

funeng:addEffect(fk.CardUsing, {
  anim_type = "negative",
  audio_index = 3,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(funeng.name) and player:getMark("@funeng") == 0 then
      if data.card.trueName == "slash" and table.contains(data.tos, player) then
        return true
      else
        return data.card:isCommonTrick()
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive(player)
  end,
})

funeng:addEffect(fk.Death, {
  audio_index = 4,
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(funeng.name)
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@funeng", 50)
  end,
})

funeng:addEffect(fk.StartPlayCard, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(funeng.name) and
      player:compareDistance(target, 1, "<=") and not target:isKongcheng()
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local cards = target:getCardIds("h")
    target.ai:sortCards(cards, "use_priority", true)
    local yes = false
    for _, id in ipairs(cards) do
      if not yes then
        if target:canUseOrResponseInCurrent(Fk:getCardById(id)) then
          yes = true
          room:setCardMark(Fk:getCardById(id), "@@funeng-inhand-phase", 1)
        end
      else
        room:setCardMark(Fk:getCardById(id), "@@funeng-inhand-phase", 0)
      end
    end
    if not yes then
      room:setCardMark(Fk:getCardById(cards[1]), "@@funeng-inhand-phase", 1)
    end
  end,
})

funeng:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@funeng", 0)
end)

return funeng
