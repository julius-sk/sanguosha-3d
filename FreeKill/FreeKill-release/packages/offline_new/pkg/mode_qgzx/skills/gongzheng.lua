
local gongzheng = fk.CreateSkill({
  name = "gongzheng",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["gongzheng"] = "公正",
  [":gongzheng"] = "锁定技，准备阶段，若你判定区有牌，你弃置一张你判定区的牌。",

  ["$gongzheng"] = "公正以待，显其威法。",
}

gongzheng:addEffect(fk.EventPhaseStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(gongzheng.name) and player.phase == Player.Start and
      #player:getCardIds("j") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = player,
      flag = "j",
      skill_name = gongzheng.name,
    })
    room:throwCard(card, gongzheng.name, player, player)
  end,
})

return gongzheng
