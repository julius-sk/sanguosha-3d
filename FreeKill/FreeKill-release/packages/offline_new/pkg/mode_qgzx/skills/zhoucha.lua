
local zhoucha = fk.CreateSkill {
  name = "zhoucha",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["zhoucha"] = "昼刹",
  [":zhoucha"] = "锁定技，准备阶段，你进行一次判定，你获得生效后的判定牌，若此牌为红色，你本回合使用【杀】的次数+2。",
}

zhoucha:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhoucha.name) and player.phase == Player.Start
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = zhoucha.name,
      pattern = ".|.|red",
    }
    room:judge(judge)
    if judge:matchPattern() and not player.dead then
      room:addPlayerMark(player, MarkEnum.SlashResidue.."-turn", 2)
    end
  end,
})

zhoucha:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.reason == zhoucha.name and
      player.room:getCardArea(data.card:getEffectiveId()) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, zhoucha.name, nil, true, player)
  end,
})

return zhoucha
