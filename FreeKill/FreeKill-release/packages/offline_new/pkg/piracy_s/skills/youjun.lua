
local youjun = fk.CreateSkill {
  name = "ofl_evil__youjun",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_evil__youjun"] = "幽峻",
  [":ofl_evil__youjun"] = "锁定技，黑色【杀】对你无效。",
}

youjun:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(youjun.name) and
      data.card.trueName == "slash" and data.to == player and data.card.color == Card.Black
  end,
  on_use = function (self, event, target, player, data)
    player.room:broadcastPlaySound("./packages/standard_cards/audio/card/nioh_shield")
    player.room:setEmotion(player, "./packages/standard_cards/image/anim/nioh_shield")
    data:setNullified(player)
  end,
})

return youjun
