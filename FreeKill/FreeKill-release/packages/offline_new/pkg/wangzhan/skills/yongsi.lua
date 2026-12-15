
local yongsi = fk.CreateSkill{
  name = "wzzz__yongsi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__yongsi"] = "庸肆",
  [":wzzz__yongsi"] = "锁定技，摸牌阶段，你摸X张牌（X为全场势力数且至少为3）；弃牌阶段开始时，你弃置一张牌或失去1点体力。",

  ["#wzzz__yongsi-discard"] = "庸肆：你需弃置一张牌，否则失去1点体力",

  ["$wzzz__yongsi1"] = "顺应天时，玉玺命主，吾必得天下！",
  ["$wzzz__yongsi2"] = "嗯哼哼嘿嘿嘿嘿~玉玺已得，天下唾手可得。",
}

yongsi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yongsi.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local kingdoms = {}
    for _, p in ipairs(room.alive_players) do
      table.insertIfNeed(kingdoms, p.kingdom)
    end
    data.n = math.max(#kingdoms, 3)
  end,
})

yongsi:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yongsi.name) and player.phase == Player.Discard
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:isNude() or #room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = yongsi.name,
      prompt = "#wzzz__yongsi-discard",
      cancelable = true,
    }) == 0 then
      room:loseHp(player, 1, yongsi.name)
    end
  end,
})

return yongsi
