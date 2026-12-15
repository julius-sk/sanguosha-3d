
local yaowu = fk.CreateSkill{
  name = "wzzz__yaowu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__yaowu"] = "耀武",
  [":wzzz__yaowu"] = "锁定技，当你受到伤害时，若对你造成伤害的牌为红色，伤害来源摸一张牌，否则你摸一张牌。",

  ["$wzzz__yaowu1"] = "一个能打的都没有吗？",
  ["$wzzz__yaowu2"] = "再砍中我一刀，就算你赢！",
}

yaowu:addEffect(fk.DamageInflicted, {
  mute = true,
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(yaowu.name) then
      if data.card == nil or data.card.color ~= Card.Red then
        return true
      else
        return data.from and not data.from.dead
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    if data.card.color ~= Card.Red then
      player.room:notifySkillInvoked(player, yaowu.name, "masochism")
      player:broadcastSkillInvoke(yaowu.name, 1)
      player:drawCards(1, yaowu.name)
    else
      player.room:notifySkillInvoked(player, yaowu.name, "negative")
      player:broadcastSkillInvoke(yaowu.name, 2)
      data.from:drawCards(1, yaowu.name)
    end
  end,
})

return yaowu
