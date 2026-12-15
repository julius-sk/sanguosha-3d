local wd__daibing = fk.CreateSkill {
  name = "wd__daibing"
}

Fk:loadTranslationTable{
  ['wd__daibing'] = '岱兵',
  ['#wd__daibing-invoke'] = '岱兵：你可以摸一张牌，结束出牌阶段，然后执行一个额外的出牌阶段',
  [':wd__daibing'] = '当你于出牌阶段内使用黑色牌结算后，若此牌造成过伤害，你可以摸一张牌并结束出牌阶段，然后你执行一个额外的出牌阶段。',
}

wd__daibing:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wd__daibing.name) and player.phase == Player.Play and data.card.color == Card.Black and
      data.damageDealt
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = wd__daibing.name,
      prompt = "#wd__daibing-invoke"
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, wd__daibing.name)
    local current = room.logic:getCurrentEvent()
    local use_event = current:findParent(GameEvent.UseCard)
    if not use_event then return end
    local phase_event = use_event:findParent(GameEvent.Phase)
    if not phase_event then return end
    use_event:addExitFunc(function()
      phase_event:shutdown()
    end)
    player:gainAnExtraPhase(Player.Play, true)
  end,
})

return wd__daibing
