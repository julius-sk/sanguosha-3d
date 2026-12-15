-- General: 威公孙瓒 (tj296__weigongsunzan)
-- Skill: 追讨 (tj296__zhuitao)
-- adapted from tenyear/pkg/tenyear_wei/skills/zhuitao.lua

local zhuitao = fk.CreateSkill{
  name = "tj296__zhuitao",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["tj296__zhuitao"] = "追讨",
  [":tj296__zhuitao"] = "连招技（黑色牌+伤害牌），你可以选择一名本回合未以此法选择过的其他角色并摸两张牌，本回合你计算其距离视为1；你对其使用伤害牌或黑色牌后，每满足一项便可弃置其一张牌。",

  ["#tj296__zhuitao-choose"] = "追讨：你可以选择一名其他角色并摸两张牌，本回合你计算与其距离视为1",
  ["@@tj296__zhuitao"] = "追讨 +伤害牌",
  ["@@tj296__zhuitao-turn"] = "追讨",
}

local record = "tj296__zhuitao_tos-turn"

zhuitao:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuitao.name) and
      data.extra_data and data.extra_data.combo_skill and data.extra_data.combo_skill[zhuitao.name] and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not table.contains(player:getTableMark(record), p.id)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local mark = player:getTableMark(record)
    local tos = table.filter(room:getOtherPlayers(player, false), function(p)
      return not table.contains(mark, p.id)
    end)
    tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = tos,
      skill_name = zhuitao.name,
      prompt = "#tj296__zhuitao-choose",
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
    room:addPlayerMark(to, "@@tj296__zhuitao-turn", 1)
    room:addTableMark(player, record, to.id)
    player:drawCards(2, zhuitao.name)
  end,
})

-- combo tracking: a black card followed by a damage card
zhuitao:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuitao.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("@@tj296__zhuitao") > 0 and data.card.is_damage_card then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[zhuitao.name] = true
    end
    room:setPlayerMark(player, "@@tj296__zhuitao", data.card.color == Card.Black and 1 or 0)
  end,
})

zhuitao:addEffect("distance", {
  fixed_func = function(self, from, to)
    if table.contains(from:getTableMark(record), to.id) then
      return 1
    end
  end,
})

zhuitao:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead and (data.card.color == Card.Black or data.card.is_damage_card) then
      local mark = player:getTableMark(record)
      local tos = table.filter(data.tos, function(p)
        return table.contains(mark, p.id) and not p.dead and not p:isNude()
      end)
      if #tos > 0 then
        player.room:sortByAction(tos)
        event:setCostData(self, { tos = tos, no_indicate = true })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    if data.card.color == Card.Black then n = n + 1 end
    if data.card.is_damage_card then n = n + 1 end
    for _, p in ipairs(event:getCostData(self).tos) do
      if player.dead then break end
      if not p.dead and not p:isNude() then
        local cards = room:askToChooseCards(player, {
          target = p,
          flag = "he",
          skill_name = zhuitao.name,
          min = 1,
          max = n,
          cancelable = true,
        })
        if #cards > 0 then
          room:throwCard(cards, zhuitao.name, p, player)
        end
      end
    end
  end,
})

zhuitao:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@@tj296__zhuitao", 0)
end)

-- AI：摸两张总是值得；优先选攻击范围外的敌人（距离变1），其次任一敌人，再次任一角色。
-- 用牌后弃置：只弃敌人的牌，先装备后手牌
zhuitao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local ts = ai:getEnabledTargets()
    local to = table.find(ts, function(p) return ai:isEnemy(p) and not ai.player:inMyAttackRange(p) end)
      or table.find(ts, function(p) return ai:isEnemy(p) end) or ts[1]
    return to and { to } or {}, 1
  end,
})
zhuitao:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data
    if not ai:isEnemy(ai.room:getPlayerById(ex.to)) then return {}, 0 end
    local ids = {}
    for _, area in ipairs({ "$Equip", "$Hand" }) do
      for _, t in ipairs(ai.data.data) do
        if t[1] == area then table.insertTable(ids, t[2]) end
      end
    end
    return table.slice(ids, 1, ex.max + 1), 1
  end,
})

return zhuitao
