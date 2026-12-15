local jizhan = fk.CreateSkill {
  name = "impasse_jizhan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["impasse_jizhan"] = "激战",
  [":impasse_jizhan"] = "锁定技，你造成伤害后，回复1点体力；当你的手牌数小于X时，你将手牌补至X（X为存活角色数）。",
}

jizhan:addEffect(fk.Damage, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jizhan.name) and player:isWounded()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:recover {
      who = player,
      num = 1,
      skillName = jizhan.name,
    }
  end,
})

jizhan:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    local room = player.room
    if player:hasSkill(jizhan.name) and player:getHandcardNum() < #room.alive_players then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(#player.room.alive_players - player:getHandcardNum(), jizhan.name)
  end,
})

return jizhan
