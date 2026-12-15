
local xiaoge = fk.CreateSkill {
  name = "ofl_shi__xiaoge",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_shi__xiaoge"] = "骁戈",
  [":ofl_shi__xiaoge"] = "锁定技，你使用的【杀】：对因〖飞径〗成为额外目标的角色造成的伤害+1；"..
  "若仅指定了一名角色为目标，此牌结算两次。",

  ["$ofl_shi__xiaoge1"] = "有此骁勇将士，我何战不可得胜？",
  ["$ofl_shi__xiaoge2"] = "此战收益颇丰，尔等皆有奖赏。",
  ["$ofl_shi__xiaoge3"] = "小子，可能再与我战百八回合？",
  ["$ofl_shi__xiaoge4"] = "我也不以多欺少，可敢与我单挑？",
}

xiaoge:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  audio_index = { 1, 2 },
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(xiaoge.name) and
      data.card and data.card.trueName == "slash" then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return use_event and ((use_event.data.extra_data or {}).ofl_shi__feijing or {})[data.to]
    end
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(1)
  end,
})

xiaoge:addEffect(fk.TargetSpecified, {
  audio_index = { 3, 4 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiaoge.name) and
      data.card.trueName == "slash" and data:isOnlyTarget(data.to)
  end,
  on_use = function(self, event, target, player, data)
    data.use.additionalEffect = 1
  end,
})

return xiaoge
