local zhixi = fk.CreateSkill {
  name = "mini__zhixi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__zhixi"] = "止息",
  [":mini__zhixi"] = "锁定技，当你使用【杀】或锦囊牌时，需弃置一张手牌，否则此牌无效。",
}

zhixi:addEffect(fk.CardUsing, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhixi.name) and
      (data.card.trueName == "slash" or data.card.type == Card.TypeTrick)
  end,
  on_use = function(self, event, target, player, data)
    if
      #player.room:askToDiscard(
        player,
        {
          min_num = 1,
          max_num = 1,
          include_equip = false,
          skill_name = zhixi.name,
          cancelable = true,
        }
      ) == 0
    then
      data:setNullified()
    end
  end,
})

return zhixi
