
local tingwei = fk.CreateSkill{
  name = "ofl__tingwei",
}

Fk:loadTranslationTable{
  ["ofl__tingwei"] = "霆威",
  [":ofl__tingwei"] = "你使用【杀】指定目标后，你可以令其所有技能失效直到其下次受到伤害，若其受到此【杀】伤害，则弃置装备区所有牌且此伤害+1。",

  ["#ofl__tingwei-invoke"] = "霆威：是否对 %dest 发动“霆威”，令其技能失效直到其下次受到伤害？",
  ["@@ofl__tingwei"] = "霆威 技能失效",
}

tingwei:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tingwei.name) and
      data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tingwei.name,
      prompt = "#ofl__tingwei-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(data.to, "@@ofl__tingwei", 1)
    data.extra_data = data.extra_data or {}
    data.extra_data.ofl__tingwei = data.extra_data.ofl__tingwei or {}
    table.insertIfNeed(data.extra_data.ofl__tingwei, data.to)
  end,
})

tingwei:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if target == player and not player.dead then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if use_event then
        return use_event.data.extra_data and
          table.contains(use_event.data.extra_data.ofl__tingwei or {}, player)
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    player:throwAllCards("e", tingwei.name)
    data:changeDamage(1)
  end,
})

tingwei:addEffect(fk.Damaged, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@ofl__tingwei", 0)
  end,
})

tingwei:addEffect("invalidity", {
  invalidity_func = function (self, from, skill)
    return from:getMark("@@ofl__tingwei") > 0 and skill:isPlayerSkill(from)
  end,
})

return tingwei
