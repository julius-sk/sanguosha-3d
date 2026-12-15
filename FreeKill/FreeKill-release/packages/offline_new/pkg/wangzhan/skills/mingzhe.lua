
local mingzhe = fk.CreateSkill{
  name = "wzzz__mingzhe",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__mingzhe_1v2"
    else
      return "wzzz__mingzhe_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__mingzhe"] = "明哲",
  [":wzzz__mingzhe"] = "当你于回合外或摸牌阶段失去红色牌后，你可以展示之并摸一张牌。<br>"..
  "若为团队模式，增加描述：摸牌阶段限一次。",

  [":wzzz__mingzhe_role"] = "当你于回合外或摸牌阶段失去红色牌后，你可以展示之并摸一张牌。",
  [":wzzz__mingzhe_1v2"] = "当你于回合外或摸牌阶段失去红色牌后（摸牌阶段限一次），你可以展示之并摸一张牌。",

  ["#wzzz__mingzhe-invoke"] = "明哲：是否展示你失去的红色牌并摸一张牌？",

  ["$wzzz__mingzhe1"] = "明以洞察，哲以保身。",
  ["$wzzz__mingzhe2"] = "塞翁失马，焉知非福？",
}

mingzhe:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(mingzhe.name) then
      if player.phase == Player.Draw then
        if player:usedSkillTimes(mingzhe.name, Player.HistoryPhase) > 0 and
          (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode")) then
          return
        end
      elseif player.room:getCurrent() == player then
        return
      end
      for _, move in ipairs(data) do
        if move.from == player and (move.to ~= player or (move.toArea ~= Card.PlayerHand and move.toArea ~= Card.PlayerEquip)) then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              info.beforeCard.color == Card.Red then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = mingzhe.name,
      prompt = "#wzzz__mingzhe-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = {}
    for _, move in ipairs(data) do
      if move.from == player and (move.to ~= player or (move.toArea ~= Card.PlayerHand and move.toArea ~= Card.PlayerEquip)) then
        for _, info in ipairs(move.moveInfo) do
          if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
            info.beforeCard.color == Card.Red and room:getCardArea(info.cardId) == Card.PlayerHand then
            table.insert(cards, info.cardId)
          end
        end
      end
    end
    if #cards > 0 then
      for _, p in ipairs(player.room.alive_players) do
        local to_show = table.filter(cards, function(id)
          return room:getCardOwner(id) == p
        end)
        if #to_show > 0 then
          p:showCards(to_show)
        end
      end
    end
    if not player.dead then
      player:drawCards(1, mingzhe.name)
    end
  end,
})

return mingzhe
