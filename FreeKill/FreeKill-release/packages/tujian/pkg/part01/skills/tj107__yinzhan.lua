-- General: tj107__shiweiyan (势魏延)  Skill: tj107__yinzhan (饮战)
-- adapted from mobile/pkg/mobile_bingshi/skills/yinzhan.lua (GPL-3.0)
local tj107__yinzhan = fk.CreateSkill {
  name = "tj107__yinzhan",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["tj107__yinzhan"] = "饮战",
  [":tj107__yinzhan"] = "锁定技，当你使用【杀】对一名角色造成伤害时，若你的：体力值小于等于其，此【杀】对其造成的伤害+1；手牌数小于等于其，你于此【杀】结算结束后弃置其一张牌。乘势：你回复1点体力并获得其弃置的牌。",

}

tj107__yinzhan:addEffect(fk.DamageCaused, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj107__yinzhan.name) and
        data.card and data.card.trueName == "slash" and
        data.to:isAlive() and
        (player.hp <= data.to.hp or player:getHandcardNum() <= data.to:getHandcardNum())
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.hp <= data.to.hp and player:getHandcardNum() <= data.to:getHandcardNum() then
      player:broadcastSkillInvoke(tj107__yinzhan.name, 3)
    else
      player:broadcastSkillInvoke(tj107__yinzhan.name, math.random(1, 2))
    end
    room:notifySkillInvoked(player, tj107__yinzhan.name, "offensive")

    local damageIncreased = false
    if player.hp <= data.to.hp then
      damageIncreased = true
      data:changeDamage(1)
    end
    if player:getHandcardNum() <= data.to:getHandcardNum() then
      local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if not use_event then
        return false
      end
      local use = use_event.data
      use.extra_data = use.extra_data or {}
      use.extra_data.yinzhanUser = player
      use.extra_data.yinzhanTargets = use.extra_data.yinzhanTargets or {}
      table.insert(use.extra_data.yinzhanTargets, data.to)
      if damageIncreased then
        use.extra_data.yinzhanChengShi = use.extra_data.yinzhanChengShi or {}
        table.insert(use.extra_data.yinzhanChengShi, data.to)
      end
    end
  end,
})

tj107__yinzhan:addEffect(fk.CardUseFinished, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return (data.extra_data or {}).yinzhanUser == player and player:isAlive()
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj107__yinzhan.name
    local room = player.room
    room:sortByAction(data.extra_data.yinzhanTargets)

    for _, p in ipairs(data.extra_data.yinzhanTargets) do
      local throw_card
      if p:isAlive() and not p:isNude() then
        local card = room:askToChooseCard(player, {
          flag = "he",
          skill_name = skillName,
          target = p,
        })
        throw_card = card
        room:throwCard(card, skillName, p, player)
      end

      if table.contains(data.extra_data.yinzhanChengShi or {}, p) then
        table.removeOne(data.extra_data.yinzhanChengShi, p)
        room:recover {
          who = player,
          num = 1,
          recoverBy = player,
          skillName = skillName,
        }

        if throw_card and room:getCardArea(throw_card) == Card.DiscardPile then
          room:obtainCard(player, throw_card, true, fk.ReasonPrey, player, skillName)
        end
      end
    end
  end,
})

return tj107__yinzhan
