-- General: 夏侯霸 (tj140__xiahouba) / Skill: 咆哮（由豹变获得）
-- adapted from standard_ex/pkg/general/skills/paoxiao.lua (FreeKill community package, GPL-3.0)
-- 【杀】只能被【闪】（或当【闪】用的牌）抵消，所以「被抵消」即「被【闪】抵消」。
local paoxiao = fk.CreateSkill{
  name = "tj140__paoxiao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj140__paoxiao"] = "咆哮",
  [":tj140__paoxiao"] = "锁定技，你使用【杀】无次数限制。若你使用的【杀】被【闪】抵消，你本回合下一次造成【杀】的伤害时，此伤害+1。",

  ["@tj140__paoxiao-turn"] = "咆哮",
}

paoxiao:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return player:hasSkill(paoxiao.name) and card and skill.trueName == "slash_skill" and scope == Player.HistoryPhase
  end,
})

paoxiao:addEffect(fk.CardEffectCancelledOut, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player == target and data.card.trueName == "slash" and player:hasSkill(paoxiao.name)
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj140__paoxiao-turn")
  end,
})

paoxiao:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player == target and data.card and data.card.trueName == "slash" and
      player:getMark("@tj140__paoxiao-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    data:changeDamage(player:getMark("@tj140__paoxiao-turn"))
    player.room:setPlayerMark(player, "@tj140__paoxiao-turn", 0)
  end,
})

return paoxiao
