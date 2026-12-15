
local duanliang = fk.CreateSkill{
  name = "wzzz__duanliang",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__duanliang_1v2"
    else
      return "wzzz__duanliang_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__duanliang"] = "断粮",
  [":wzzz__duanliang"] = "你可以将一张黑色非锦囊牌当【兵粮寸断】使用；若你于本回合未造成过伤害，你使用【兵粮寸断】无距离限制。<br>"..
  "若为团队模式，修改为：你对手牌数不小于你的角色使用【兵粮寸断】无距离限制。",

  [":wzzz__duanliang_1v2"] = "你可以将一张黑色非锦囊牌当【兵粮寸断】使用；你对手牌数不小于你的角色使用【兵粮寸断】无距离限制。",
  [":wzzz__duanliang_role"] = "你可以将一张黑色非锦囊牌当【兵粮寸断】使用；若你于本回合未造成过伤害，你使用【兵粮寸断】无距离限制。",

  ["#wzzz__duanliang"] = "断粮：你可以将一张黑色非锦囊牌当【兵粮寸断】使用",

  ["$wzzz__duanliang1"] = "兵行无常，计行断粮。",
  ["$wzzz__duanliang2"] = "焚其粮营，断其粮道。",
}

duanliang:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    if room:getCurrent() == player and
      not (room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode") or room:isGameMode("3v3_mode")) and
      #room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player
      end, Player.HistoryTurn) > 0 then
      room:setPlayerMark(player, "wzzz__duanliang_damage-turn", 1)
    end
  end
end)

duanliang:addEffect("viewas", {
  anim_type = "control",
  pattern = "supply_shortage",
  prompt = "#wzzz__duanliang",
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|black|.|.|basic,equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return nil end
    local c = Fk:cloneCard("supply_shortage")
    c.skillName = duanliang.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
})

duanliang:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(duanliang.name, true) and
      player.room:getCurrent() == player
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "wzzz__duanliang_damage-turn", 1)
  end,
})

duanliang:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    if player:hasSkill(duanliang.name) and card and card.name == "supply_shortage" then
      if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
        return to:getHandcardNum() >= player:getHandcardNum()
      else
        return player:getMark("wzzz__duanliang_damage-turn") == 0
      end
    end
  end,
})

return duanliang
