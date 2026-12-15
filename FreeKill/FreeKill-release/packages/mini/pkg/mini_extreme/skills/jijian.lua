local jijian = fk.CreateSkill {
  name = "mini__jijian",
}

Fk:loadTranslationTable{
  ["mini__jijian"] = "讥谏",
  [":mini__jijian"] = "出牌阶段结束时，你可以秘密标记一张基本牌或锦囊牌，当此牌于你的回合外进入弃牌堆后，你可以对一名其他角色"..
  "造成1点伤害。",

  ["#mini__jijian-ask"] = "讥谏：你可以秘密标记一张牌，此牌于回合外进入弃牌堆后，你可以造成1点伤害",
  ["@@mini__jijian"] = "讥谏",
  ["#mini__jijian-choose"] = "讥谏：你可以对一名其他角色造成1点伤害",

  ["$mini__jijian1"] = "公虚国远征，使内外萧条，真天下英雄也！",
  ["$mini__jijian2"] = "肃慎不贡楛矢，丁零盗汉牛羊，今可并案矣。",
}

jijian:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jijian.name) and player.phase == Player.Play and
      not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = jijian.name,
      pattern = ".|.|.|.|.|^equip",
      prompt = "#mini__jijian-ask",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = Fk:getCardById(event:getCostData(self).cards[1])
    room:setCardMark(card, "@@mini__jijian", player.id)
  end,
})

jijian:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(jijian.name) and player.room:getCurrent() ~= player and
      #player.room:getOtherPlayers(player, false) > 0 then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            if info.beforeCard:getMark("@@mini__jijian") == player.id then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = jijian.name,
      prompt = "#mini__jijian-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:damage{
      from = player,
      to = event:getCostData(self).tos[1],
      damage = 1,
      skillName = jijian.name,
    }
  end,

  can_refresh = Util.TrueFunc,
  on_refresh = function (self, event, target, player, data)
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if Fk:getCardById(info.cardId):getMark("@@mini__jijian") == player.id then
            player.room:setCardMark(Fk:getCardById(info.cardId), "@@mini__jijian", 0)
          end
        end
      end
    end
  end,
})

return jijian
