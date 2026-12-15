
local buqu = fk.CreateSkill{
  name = "fhyx_ex__buqu",
  tags = { Skill.Compulsory },
  derived_piles = "fhyx_ex__buqu_scar",
}

Fk:loadTranslationTable {
  ["fhyx_ex__buqu"] = "不屈",
  [":fhyx_ex__buqu"] = "锁定技，当你不因〖不屈〗进入濒死状态时，你将体力回复至1点并重置〖奋激〗，然后将牌堆顶的一张牌置于武将牌上，称为“创”，"..
  "若与另一张“创”点数相同，移去此“创”；当你移去“创”时，你失去等量的体力；你的手牌上限+X（X为“创”的数量）。",

  ["fhyx_ex__buqu_scar"] = "创",

  ["$fhyx_ex__buqu1"] = "",
  ["$fhyx_ex__buqu2"] = "",
}

buqu:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(buqu.name) then
      if not data.hpLost then
        return true
      else
        local hplost_event = player.room.logic:getCurrentEvent():findParent(GameEvent.LoseHp)
        if hplost_event == nil or hplost_event.data.skillName ~= buqu.name then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:setSkillBranchUseHistory("fhyx_ex__fenji")
    if player.hp < 1 then
      room:recover{
        who = player,
        num = 1 - player.hp,
        recoverBy = player,
        skillName = buqu.name,
      }
    end
    local card = room:getNCards(1)[1]
    player:addToPile("fhyx_ex__buqu_scar", card, true, buqu.name)
    if player.dead or not table.contains(player:getPile("fhyx_ex__buqu_scar"), card) then return end
    local success = true
    for _, id in pairs(player:getPile("fhyx_ex__buqu_scar")) do
      if id ~= card and Fk:getCardById(id).number == Fk:getCardById(card).number then
        success = false
        break
      end
    end
    if not success then
      room:moveCardTo(card, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, buqu.name, nil, true, player)
    end
  end,
})

buqu:addEffect(fk.AfterCardsMove, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(buqu.name) then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromSpecialName == "fhyx_ex__buqu_scar" then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromSpecialName == "fhyx_ex__buqu_scar" then
            n = n + 1
          end
        end
      end
    end
    room:loseHp(player, n, buqu.name, player)
  end,
})

buqu:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:hasSkill(buqu.name) then
      return #player:getPile("fhyx_ex__buqu_scar")
    end
  end,
})

return buqu
