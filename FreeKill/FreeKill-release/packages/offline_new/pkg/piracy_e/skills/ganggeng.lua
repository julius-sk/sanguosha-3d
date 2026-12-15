
local ganggeng = fk.CreateSkill {
  name = "ofl_shi__ganggeng",
}

Fk:loadTranslationTable{
  ["ofl_shi__ganggeng"] = "刚鲠",
  [":ofl_shi__ganggeng"] = "出牌阶段限一次，你可以将至少两张手牌交给一名其他角色。"..
  "回合结束时，若其手牌数：为全场最多，你将手牌摸至与其相同；不为全场最多，你弃置其手牌至与你相同。",

  ["#ofl_shi__ganggeng"] = "刚鲠：将至少两张手牌交给一名角色，回合结束时根据其是否手牌最多执行效果",
  ["@@ofl_shi__ganggeng-turn"] = "刚鲠",
  ["#ofl_shi__ganggeng-discard"] = "刚鲠：弃置 %dest %arg张手牌",

  ["$ofl_shi__ganggeng1"] = "犯颜敢谏，何惧一死乎？",
  ["$ofl_shi__ganggeng2"] = "丰有良言，将军何不纳之？",
  ["$ofl_shi__ganggeng3"] = "将军今得天时，此战必可胜之。",
  ["$ofl_shi__ganggeng4"] = "唉，大势去矣，大势去矣！",
}

ganggeng:addEffect("active", {
  anim_type = "support",
  audio_index = { 1, 2 },
  prompt = "#ofl_shi__ganggeng",
  min_card_num = 2,
  target_num = 1,
  can_use = function (self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(target, "@@ofl_shi__ganggeng-turn", player)
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, ganggeng.name, nil, false, player)
  end,
})

ganggeng:addEffect(fk.TurnEnd, {
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(ganggeng.name) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:getMark("@@ofl_shi__ganggeng-turn") == player
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player, false)) do
      if p:getMark("@@ofl_shi__ganggeng-turn") == player then
        room:setPlayerMark(p, "@@ofl_shi__ganggeng-turn", 0)
        if not player.dead then
          room:doIndicate(player, { p })
          if table.every(room.alive_players, function (q)
            return p:getHandcardNum() >= q:getHandcardNum()
          end) then
            player:broadcastSkillInvoke(ganggeng.name, 3)
            room:notifySkillInvoked(player, ganggeng.name, "drawcard")
            if p:getHandcardNum() >= player:getHandcardNum() then
              player:drawCards(p:getHandcardNum() - player:getHandcardNum(), ganggeng.name)
            end
          else
            player:broadcastSkillInvoke(ganggeng.name, 4)
            room:notifySkillInvoked(player, ganggeng.name, "control")
            local n = p:getHandcardNum() - player:getHandcardNum()
            if n > 0 then
              local cards = room:askToChooseCards(player, {
                min = n,
                max = n,
                target = p,
                flag = "h",
                skill_name = ganggeng.name,
                prompt = "#ofl_shi__ganggeng-discard::"..p.id..":"..n,
              })
              room:throwCard(cards, ganggeng.name, p, player)
            end
          end
        end
      end
    end
  end,
})

return ganggeng
