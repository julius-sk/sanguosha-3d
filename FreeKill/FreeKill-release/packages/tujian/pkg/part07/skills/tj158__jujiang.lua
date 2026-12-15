-- General: 严颜 (tj158__yanyan) / Skill: 拒降
-- original
local jujiang = fk.CreateSkill {
  name = "tj158__jujiang",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj158__jujiang"] = "拒降",
  [":tj158__jujiang"] = "转换技，①当你成为其他角色牌的目标後，你可以与其各摸一张牌，然後其本回合不能再对你使用牌。②当你使用牌时，你可以获得一名角色一张牌，然後你本回合不能再对其使用牌。",
  ["#tj158__jujiang-yang"] = "拒降：你可以与 %dest 各摸一张牌，然后其本回合不能再对你使用牌",
  ["#tj158__jujiang-yin"] = "拒降：你可以获得一名角色一张牌，然后你本回合不能再对其使用牌",
}

jujiang:addEffect(fk.TargetConfirmed, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jujiang.name) and data.from and data.from ~= player and
      player:getSwitchSkillState(jujiang.name) == fk.SwitchYang
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = jujiang.name,
      prompt = "#tj158__jujiang-yang::" .. data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    player:drawCards(1, jujiang.name)
    if not from.dead then
      from:drawCards(1, jujiang.name)
      room:addTableMark(from, "tj158__jujiang_ban-turn", player.id)
    end
  end,
})

jujiang:addEffect(fk.CardUsing, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jujiang.name) and
      player:getSwitchSkillState(jujiang.name) == fk.SwitchYin and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room:getOtherPlayers(player, false), function(p)
        return not p:isNude()
      end),
      min_num = 1,
      max_num = 1,
      skill_name = jujiang.name,
      prompt = "#tj158__jujiang-yin",
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    if not to:isNude() then
      local id = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = jujiang.name,
      })
      if id then
        room:obtainCard(player, id, false, fk.ReasonPrey, player, jujiang.name)
      end
    end
    if not player.dead then
      room:addTableMark(player, "tj158__jujiang_ban-turn", to.id)
    end
  end,
})

jujiang:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return from and to and table.contains(from:getTableMark("tj158__jujiang_ban-turn"), to.id)
  end,
})

-- AI (batch3): ① always (both draw, user is locked out of us this turn); ② take a card from the enemy with most cards.
jujiang:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
jujiang:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("he") > n then best, n = p, #p:getCardIds("he") end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return jujiang
