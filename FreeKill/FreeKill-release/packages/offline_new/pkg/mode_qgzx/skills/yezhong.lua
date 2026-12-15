
local yezhong = fk.CreateSkill {
  name = "yezhong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["yezhong"] = "夜冢",
  [":yezhong"] = "锁定技，结束阶段，你进行一次判定，你获得生效后的判定牌，若此牌为黑色，你弃置所有敌方角色各一张手牌。",

  ["#yezhong-discard"] = "夜冢：弃置 %dest 一张手牌",
}

yezhong:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yezhong.name) and player.phase == Player.Finish
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = yezhong.name,
      pattern = ".|.|black",
    }
    room:judge(judge)
    if judge:matchPattern() and not player.dead then
      for _, p in ipairs(room:getOtherPlayers(player)) do
        if p:isEnemy(player) and not p:isKongcheng() then
          room:doIndicate(player, { p })
          local card = room:askToChooseCard(player, {
            target = p,
            flag = "h",
            skill_name = yezhong.name,
            prompt = "#yezhong-discard::"..p.id,
          })
          room:throwCard(card, yezhong.name, p, player)
          if player.dead then return end
        end
      end
    end
  end,
})

yezhong:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.reason == yezhong.name and
      player.room:getCardArea(data.card:getEffectiveId()) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonJustMove, yezhong.name, nil, true, player)
  end,
})

return yezhong
