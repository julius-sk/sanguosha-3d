
local kechang = fk.CreateSkill {
  name = "ofl_shi__kechang",
  tags = { Skill.Lord, Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_shi__kechang"] = "克昌",
  [":ofl_shi__kechang"] = "主公技，锁定技，群势力角色使用【杀】无距离限制；你使用的【杀】不可被响应。",

  ["$ofl_shi__kechang1"] = "天道昭然于我，又有谁人可夺？",
  ["$ofl_shi__kechang2"] = "吾有睚眦加身，所向自无不克！",
}

kechang:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(kechang.name) and
      data.card.trueName == "slash"
  end,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive()
  end,
})

kechang:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card, to)
    return player.kingdom == "qun" and card and card.trueName == "slash" and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p:hasSkill(kechang.name)
      end)
  end,
})

return kechang
