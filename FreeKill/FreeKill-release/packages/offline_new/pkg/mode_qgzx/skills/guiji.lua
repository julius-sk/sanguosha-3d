
local guiji = fk.CreateSkill({
  name = "ofl_qg__guiji",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["ofl_qg__guiji"] = "诡计",
  [":ofl_qg__guiji"] = "锁定技，准备阶段结束时，若你的判定区内有牌，你弃置其中一张。",
}

guiji:addEffect(fk.EventPhaseEnd, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guiji.name) and player.phase == Player.Start and
      #player:getCardIds("j") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToChooseCard(player, {
      target = player,
      flag = "j",
      skill_name = guiji.name,
    })
    room:throwCard(card, guiji.name, player, player)
  end,
})

return guiji
