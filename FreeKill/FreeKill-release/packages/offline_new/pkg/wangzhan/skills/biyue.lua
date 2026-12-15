
local biyue = fk.CreateSkill{
  name = "wzzz__biyue",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__biyue_1v2"
    else
      return "wzzz__biyue_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__biyue"] = "闭月",
  [":wzzz__biyue"] = "结束阶段，若你的手牌数小于你的体力值，你可以摸两张牌，否则摸一张牌。<br>"..
  "若为团队模式，修改为：结束阶段，你可以摸一张牌，若你没有手牌，则改为摸两张牌。",

  [":wzzz__biyue_role"] = "结束阶段，若你的手牌数小于你的体力值，你可以摸两张牌，否则摸一张牌。",
  [":wzzz__biyue_1v2"] = "结束阶段，你可以摸一张牌，若你没有手牌，则改为摸两张牌。",

  ["$wzzz__biyue1"] = "梦蝶幻月，如沫虚妄。",
  ["$wzzz__biyue2"] = "水映月明，芙蓉照倩影。",
}

biyue:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(biyue.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 1
    if room:isGameMode("1v2_mode") or room:isGameMode("2v2_mode") or room:isGameMode("3v3_mode") then
      if player:isKongcheng() then
        n = 2
      end
    else
      if player:getHandcardNum() < player.hp then
        n = 2
      end
    end
    player:drawCards(n, biyue.name)
  end,
})

return biyue
