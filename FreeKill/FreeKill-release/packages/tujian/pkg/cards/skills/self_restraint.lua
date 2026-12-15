-- 故步自封：对一名其他角色使用。其随机一个技能失效，直到其下回合结束。
local skill = fk.CreateSkill {
  name = "self_restraint_skill",
}

Fk:loadTranslationTable{
  ["@self_restraint"] = "故步自封",
  ["#self_restraint-log"] = "%from 的技能 %arg 因【故步自封】失效，直到其下回合结束",
}

skill:addEffect("cardskill", {
  prompt = "#self_restraint_skill",
  target_num = 1,
  mod_target_filter = function(self, player, to_select, selected, card, extra_data)
    return to_select ~= player
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local to = effect.to
    if to.dead then return end
    local sealed = to:getTableMark("self_restraint")
    local skills = table.filter(to:getSkillNameList(), function(s)
      return not table.contains(sealed, s) and to:hasSkill(s)
    end)
    if #skills == 0 then return end
    local name = table.random(skills)
    table.insert(sealed, name)
    room:setPlayerMark(to, "self_restraint", sealed)
    room:setPlayerMark(to, "@self_restraint", table.concat(table.map(sealed, function(s) return Fk:translate(s) end), " "))
    room:invalidateSkill(to, name, nil, skill.name)
    room:sendLog{ type = "#self_restraint-log", from = to.id, arg = name, toast = true }
  end,
})

-- 目标的回合结束时恢复
skill:addEffect(fk.TurnEnd, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("self_restraint") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, name in ipairs(player:getTableMark("self_restraint")) do
      room:validateSkill(player, name, nil, skill.name)
    end
    room:setPlayerMark(player, "self_restraint", 0)
    room:setPlayerMark(player, "@self_restraint", 0)
  end,
})

return skill
