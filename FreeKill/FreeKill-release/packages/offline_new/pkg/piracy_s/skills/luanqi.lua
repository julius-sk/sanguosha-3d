
local luanqi = fk.CreateSkill {
  name = "ofl__luanqi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__luanqi"] = "鸾栖",
  [":ofl__luanqi"] = "锁定技，当【铁索连环】因重铸或弃置进入弃牌堆时，改为将之移出游戏，然后你获得一枚“鸾”标记。"..
  "当你死亡时，你移除一枚“鸾”并复活（将体力回复至上限，手牌摸至上限）。",

  ["@ofl__luanqi"] = "鸾",
}

luanqi:addEffect(fk.BeforeCardsMove, {
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(luanqi.name) then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and
          (move.moveReason == fk.ReasonRecast or move.moveReason == fk.ReasonDiscard) then
          for _, info in ipairs(move.moveInfo) do
            if Fk:getCardById(info.cardId).name == "iron_chain" then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local to_void = {}
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile and
        (move.moveReason == fk.ReasonRecast or move.moveReason == fk.ReasonDiscard) then
        for _, info in ipairs(move.moveInfo) do
          local id = info.cardId
          if Fk:getCardById(id).name == "iron_chain" then
            table.insert(to_void, id)
          end
        end
      end
    end
    if #to_void > 0 then
      local room = player.room
      room:addPlayerMark(player, "@ofl__luanqi", 1)
      for _, id in ipairs(to_void) do
        room:setCardMark(Fk:getCardById(id), MarkEnum.DestructIntoDiscard, 1)
      end
    end
  end,
})

luanqi:addEffect(fk.AskForPeachesDone, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luanqi.name) and
      player:getMark("@ofl__luanqi") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@ofl__luanqi", 1)
    if player.maxHp > player.hp then
      room:recover{
        who = player,
        num = player.maxHp - player.hp,
        recoverBy = player,
        skillName = luanqi.name,
      }
      if player.dead then return end
    end
    if player:getMaxCards() > player:getHandcardNum() then
      player:drawCards(player:getMaxCards() - player:getHandcardNum(), luanqi.name)
    end
  end,
})

luanqi:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@ofl__luanqi", 0)
end)

return luanqi
