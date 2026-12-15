
local paoxiao = fk.CreateSkill{
  name = "ofl__paoxiao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl__paoxiao"] = "咆哮",
  [":ofl__paoxiao"] = "锁定技，你使用【杀】无次数限制；你使用的【杀】指定目标时，目标角色选择一项：1.弃置一张手牌；2.此【杀】伤害+1。",

  ["#ofl__paoxiao-discard"] = "咆哮：弃置一张手牌，否则此【杀】伤害+1",
}

paoxiao:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return player:hasSkill(paoxiao.name) and card and card.trueName == "slash"
  end,
})

paoxiao:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(paoxiao.name) and
      data.card.trueName == "slash" and not data.to.dead
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.to:isKongcheng() or
      #room:askToDiscard(data.to, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = paoxiao.name,
        prompt = "#ofl__paoxiao-discard",
        cancelable = true,
      }) == 0 then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
  end,
})

return paoxiao
