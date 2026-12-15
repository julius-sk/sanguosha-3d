
local qiangxi = fk.CreateSkill{
  name = "ty_m__qiangxi",
}

Fk:loadTranslationTable{
  ["ty_m__qiangxi"] = "强袭",
  [":ty_m__qiangxi"] = "出牌阶段每名角色限一次，你可以失去1点体力或弃置一张装备牌，并选择你攻击范围内的一名其他角色，对其造成1点伤害。"..
  "若你因此令该角色进入濒死状态，则你回复1点体力。",

  ["#ty_m__qiangxi"] = "强袭：弃置一张装备牌，或点“确定”失去1点体力，对攻击范围内一名本阶段未选择过的角色造成1点伤害",

  ["$ty_m__qiangxi1"] = "",
  ["$ty_m__qiangxi2"] = "",
}

qiangxi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ty_m__qiangxi",
  max_card_num = 1,
  target_num = 1,
  can_use = Util.TrueFunc,
  card_filter = function(self, player, to_select, selected)
    return Fk:getCardById(to_select).type == Card.TypeEquip and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and
      not table.contains(player:getTableMark("ty_m__qiangxi-phase"), to_select.id) and
      player:inMyAttackRange(to_select, nil, selected_cards)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, "ty_m__qiangxi-phase", target.id)
    if #effect.cards > 0 then
      room:throwCard(effect.cards, qiangxi.name, player)
    else
      room:loseHp(player, 1, qiangxi.name)
    end
    if not target.dead then
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = qiangxi.name,
      }
    end
  end,
})

qiangxi:addEffect(fk.EnterDying, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if data.damage and data.damage.skillName == qiangxi.name and player:isWounded() and not player.dead then
      local skill_event = player.room.logic:getCurrentEvent():findParent(GameEvent.SkillEffect)
      return skill_event and skill_event.data.skill.name == qiangxi.name and skill_event.data.who == player
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:recover{
      who = player,
      num = 1,
      recoverBy = player,
      skillName = qiangxi.name,
    }
  end,
})

return qiangxi
