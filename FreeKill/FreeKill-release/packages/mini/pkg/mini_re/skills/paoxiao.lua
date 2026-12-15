
local paoxiao = fk.CreateSkill({
  name = "mini_mou__paoxiao",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["mini_mou__paoxiao"] = "咆哮",
  [":mini_mou__paoxiao"] = "锁定技，你使用【杀】无次数限制。"..
  "你使用【杀】指定目标后，若你本回合已使用过【杀】，令攻击范围内所有其他角色本回合非锁定技失效；若你装备了武器，此【杀】伤害+1。",

  ["@@mini_mou__paoxiao-turn"] = "非锁定技失效",

  ["$mini_mou__paoxiao1"] = "此仇不报，桃园之义何在！",
  ["$mini_mou__paoxiao2"] = "吴人背盟，吾定尽数杀之！",
}

paoxiao:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(paoxiao.name) and
      data.card.trueName == "slash" and data.firstTarget and
      (#player.room.logic:getEventsOfScope(GameEvent.UseCard, 2, function(e)
        return e.data.from == player and e.data.card.trueName == "slash"
      end, Player.HistoryTurn) > 1 or #player:getEquipments(Card.SubtypeWeapon) > 0)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers()) do
      if player:inMyAttackRange(p) then
        room:addPlayerMark(p, "@@mini_mou__paoxiao-turn")
        room:addPlayerMark(p, MarkEnum.UncompulsoryInvalidity .. "-turn")
      end
    end
    if #player:getEquipments(Card.SubtypeWeapon) > 0 then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
  end,
})

paoxiao:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope)
    return player:hasSkill(paoxiao.name) and skill.trueName == "slash_skill" and scope == Player.HistoryPhase
  end,
})

return paoxiao
