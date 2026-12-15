local chaopin = fk.CreateSkill {
  name = "mrss__chaopin",
}

Fk:loadTranslationTable{
  ["mrss__chaopin"] = "超频",
  [":mrss__chaopin"] = "每次变身限一次，当你的护甲不小于体力时，你可以将能量回复至上限，然后你使用牌不能被响应且退出变身状态前不能获得能量。",

  ["#mrss__chaopin-invoke"] = "超频：将能量回复至上限，你使用牌不能被响应且退出变身状态前不能获得能量",
  ["@@mrss__chaopin"] = "超频",
}

chaopin:addEffect(fk.HpChanged, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(chaopin.name) and
      data.num < 0 and player.shield >= player.hp and player:getMark("@@mrss__chaopin") == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = chaopin.name,
      prompt = "#mrss__chaopin-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@!mrss_energy", 5)
    room:setPlayerMark(player, "@@mrss__chaopin", 1)
  end,
})

chaopin:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@@mrss__chaopin") > 0 and data.card.type ~= Card.TypeEquip
  end,
  on_refresh = function (self, event, target, player, data)
    data:setDisresponsive()
  end,
})

chaopin:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@@mrss__chaopin", 0)
end)

return chaopin
