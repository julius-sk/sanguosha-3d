
local bihan = fk.CreateSkill {
  name = "ofl__bihan",
}

Fk:loadTranslationTable{
  ["ofl__bihan"] = "蔽扞",
  [":ofl__bihan"] = "每回合限一次，一名角色受到【杀】的伤害时，你可以弃置X张手牌，然后此【杀】伤害-X（X为伤害值）。",

  ["#ofl__bihan-discard"] = "蔽扞：%dest 即将受到伤害，你可以弃置%arg张手牌，令此【杀】减少等量伤害",

  ["$ofl__bihan1"] = "主公引军退还，老夫前来断后。",
  ["$ofl__bihan2"] = "孙氏基业系君一身，速退再图后计。",
}

bihan:addEffect(fk.DamageInflicted, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(bihan.name) and
      data.card and data.card.trueName == "slash" and
      player:getHandcardNum() >= data.damage and
      player:usedSkillTimes(bihan.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = data.damage
    local cards = room:askToDiscard(player, {
      min_num = n,
      max_num = n,
      include_equip = false,
      skill_name = bihan.name,
      prompt = "#ofl__bihan-discard::"..target.id..":"..n,
      cancelable = true,
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, bihan.name, player, player)
    local use_event = room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    if use_event and use_event.data.card == data.card then
      use_event.data.additionalDamage = (use_event.data.additionalDamage or 0) - data.damage
    end
    data:changeDamage(-data.damage)
  end,
})

return bihan
