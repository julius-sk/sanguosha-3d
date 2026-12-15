
local fenli = fk.CreateSkill {
  name = "wzzz__fenli",
}

Fk:loadTranslationTable{
  ["wzzz__fenli"] = "奋励",
  [":wzzz__fenli"] = "判定阶段开始前，若你的手牌数为场上最多，你可以跳过此阶段和本回合的下个摸牌阶段；"..
  "出牌阶段开始前，若你的体力值为场上最高，你可以跳过此阶段；"..
  "弃牌阶段开始前，若你的装备区里的牌数为场上最多（至少0张），你可以跳过此阶段。",

  ["$wzzz__fenli1"] = "以逸待劳，坐收渔利。",
  ["$wzzz__fenli2"] = "以主制客，占尽优势。",
}

fenli:addEffect(fk.EventPhaseChanging, {
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(fenli.name) and not data.skipped then
      if data.phase == Player.Judge then
        return table.every(player.room:getOtherPlayers(player, false), function (p)
          return p:getHandcardNum() <= player:getHandcardNum()
        end)
      elseif data.phase == Player.Play then
        return table.every(player.room:getOtherPlayers(player, false), function (p)
          return p.hp <= player.hp
        end)
      elseif data.phase == Player.Discard then
        return table.every(player.room:getOtherPlayers(player, false), function (p)
          return #p:getCardIds("e") <= #player:getCardIds("e")
        end)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local phase
    if data.phase == Player.Judge then
      phase = "ty_ex__fenli_judge"
    elseif data.phase == Player.Play then
      phase = "phase_play"
    elseif data.phase == Player.Discard then
      phase = "phase_discard"
    end
    return player.room:askToSkillInvoke(player, {
      skill_name = fenli.name,
      prompt = "#fenli-invoke:::"..phase,
    })
  end,
  on_use = function(self, event, target, player, data)
    data.skipped = true
    if data.phase == Player.Judge then
      player.room:setPlayerMark(player, "wzzz__fenli-turn", 1)
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and data.phase == Player.Draw and
      player:getMark("wzzz__fenli-turn") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.skipped = true
    player.room:setPlayerMark(player, "wzzz__fenli-turn", 0)
  end,
})

return fenli
