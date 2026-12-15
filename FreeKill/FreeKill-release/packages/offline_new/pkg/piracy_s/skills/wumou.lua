
local wumou = fk.CreateSkill {
  name = "ofl__wumou",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__wumou"] = "无谋",
  [":ofl__wumou"] = "锁定技，当你使用非伤害类锦囊牌时，你失去1点体力或移去一枚“暴怒”标记。",
}

wumou:addEffect(fk.CardUsing, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wumou.name) and
      data.card.type == Card.TypeTrick and not data.card.is_damage_card
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choices = { "loseHp" }
    if player:getMark("@baonu") > 0 then
      table.insert(choices, "lose_baonu")
    end
    if room:askToChoice(player, {
      choices = choices,
      skill_name = wumou.name,
    }) == "loseHp" then
      room:loseHp(player, 1, wumou.name)
    else
      room:removePlayerMark(player, "@baonu", 1)
    end
  end,
})

return wumou
