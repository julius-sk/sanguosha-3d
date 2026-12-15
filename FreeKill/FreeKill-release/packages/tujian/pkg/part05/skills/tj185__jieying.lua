-- General: 界甘宁 (tj185__jieganning) / Skill: 劫营
-- 原创实现。判断：
--   * “营”是全场唯一的标记；结束阶段可以放到任意角色（包括自己）旁边；
--   * 「普通技能」按鉴古裁定：锁定技也算，主公技 / 限定技 / 觉醒技 / 使命技 / 附加技能不算。
local jieying = fk.CreateSkill {
  name = "tj185__jieying",
}

Fk:loadTranslationTable{
  ["tj185__jieying"] = "劫营",
  [":tj185__jieying"] = "回合开始时，若全场没有“营”，你获得一个“营”标记。结束阶段，你可以将“营”置于一名角色的武将牌旁；有“营”的角色摸牌阶段多摸一张牌、出牌阶段可多使用一张【杀】、手牌上限+1。有“营”的其他角色回合结束后，你获得“营”和其所有牌。有“营”的其他角色死亡时，你随机获得其一个普通技能。",

  ["@@tj185__ying"] = "营",
  ["#tj185__jieying-choose"] = "劫营：你可以将“营”置于一名角色的武将牌旁",
}

local MARK = "@@tj185__ying"

jieying:addEffect(fk.TurnStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieying.name) and
      not table.find(player.room.alive_players, function(p) return p:getMark(MARK) > 0 end)
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, MARK, 1)
  end,
})

jieying:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jieying.name) and player.phase == Player.Finish and
      player:getMark(MARK) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      skill_name = jieying.name,
      prompt = "#tj185__jieying-choose",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, MARK, 0)
    room:setPlayerMark(event:getCostData(self).tos[1], MARK, 1)
  end,
})

-- “营”的效果（不需要甘宁有此技能时也生效，只要“营”在）
jieying:addEffect(fk.DrawNCards, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark(MARK) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 1
  end,
})
jieying:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if player:getMark(MARK) > 0 and skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return 1
    end
  end,
})
jieying:addEffect("maxcards", {
  correct_func = function(self, player)
    return player:getMark(MARK) > 0 and 1 or 0
  end,
})

-- 有“营”的其他角色回合结束后：你获得“营”和其所有牌
jieying:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jieying.name) and target ~= player and target:getMark(MARK) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(target, MARK, 0)
    room:setPlayerMark(player, MARK, 1)
    local ids = target:getCardIds("hej")
    if #ids > 0 then
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonPrey, jieying.name, nil, false, player)
    end
  end,
})

-- 有“营”的其他角色死亡时：随机获得其一个普通技能
jieying:addEffect(fk.Death, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jieying.name) and target ~= player and target:getMark(MARK) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(target, MARK, 0)
    local skills = table.filter(target:getSkillNameList(), function(name)
      local s = Fk.skills[name]
      return s and not name:endsWith("&") and not s:hasTag(Skill.Lord) and not s:hasTag(Skill.Limited) and
        not s:hasTag(Skill.Wake) and not s:hasTag(Skill.Quest) and not s:hasTag(Skill.AttachedKingdom) and
        not player:hasSkill(name, true)
    end)
    if #skills > 0 then
      room:handleAddLoseSkills(player, table.random(skills))
    end
  end,
})

-- AI: hand the "ying" to the enemy with the most cards - after their turn ganning takes the ying and
-- all their cards. Never to a friend (they would be stripped); with no enemy, keep it.
jieying:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, -1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("hej") > n then best, n = p, #p:getCardIds("hej") end
    end
    return best and { best } or {}, 1
  end,
})
-- gaining the ying / taking it back with all cards / gaining a skill: always beneficial
jieying:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return jieying
