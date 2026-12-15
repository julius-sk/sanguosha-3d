-- General: tj350__zhangmancheng (张曼成)  Skill: 掠城
-- adapted from tenyear/pkg/tenyear_huicui/skills/luecheng.lua

local tj350__lvecheng = fk.CreateSkill {
  name = "tj350__lvecheng",
}

Fk:loadTranslationTable{
  ["tj350__lvecheng"] = "掠城",
  [":tj350__lvecheng"] = "出牌阶段限一次，你可以选择一名其他角色并标记所有手牌中的【杀】，令你本回合对其使用标记过的【杀】无次数限制，然后此回合结束时，其展示所有手牌，若其中有【杀】，其可以对你依次使用这些【杀】。",

  ["#tj350__lvecheng"] = "掠城：选择一名其他角色，本回合对其使用当前手牌中的【杀】无次数限制",
  ["@@tj350__lvecheng-turn"] = "被掠城",
  ["@@tj350__lvecheng-inhand-turn"] = "掠城",
  ["#tj350__lvecheng-slash"] = "掠城：你可以依次对 %dest 使用手牌中所有【杀】！",
}

tj350__lvecheng:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj350__lvecheng",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj350__lvecheng.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(target, "@@tj350__lvecheng-turn", player.id)
    local card
    for _, id in ipairs(player:getCardIds("h")) do
      card = Fk:getCardById(id)
      if card.trueName == "slash" then
        room:setCardMark(card, "@@tj350__lvecheng-inhand-turn", 1)
      end
    end
  end,
})

tj350__lvecheng:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and to and table.contains(to:getTableMark("@@tj350__lvecheng-turn"), player.id) and
      card.trueName == "slash" and card:getMark("@@tj350__lvecheng-inhand-turn") > 0
  end,
})

tj350__lvecheng:addEffect(fk.TurnEnd, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and
      not player:isKongcheng() and
      table.find(player:getTableMark("@@tj350__lvecheng-turn"), function (id)
        return not player.room:getPlayerById(id).dead
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:showCards(player:getCardIds("h"))
    if player.dead then return end
    local slashs = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    local targets = table.map(player:getTableMark("@@tj350__lvecheng-turn"), Util.Id2PlayerMapper)
    targets = table.filter(targets, function(p)
      return not p.dead
    end)
    while not player.dead and #slashs > 0 and #targets > 0 do
      local use = room:askToUseCard(player, {
        skill_name = tj350__lvecheng.name,
        pattern = "slash|.|.|hand|.|.|" .. table.concat(slashs, ","),
        prompt = "#tj350__lvecheng-slash::"..targets[1].id,
        cancelable = true,
        extra_data = {
          bypass_distances = true,
          bypass_times = true,
          exclusive_targets = player:getTableMark("@@tj350__lvecheng-turn"),
        }
      })
      if use then
        use.extraUse = true
        room:useCard(use)
      else
        break
      end
      slashs = table.filter(slashs, function(id)
        return table.contains(player:getCardIds("h"), id) and Fk:getCardById(id).trueName == "slash"
      end)
      targets = table.filter(targets, function(p)
        return not p.dead
      end)
    end
  end,
})

tj350__lvecheng:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and
      data.card:getMark("@@tj350__lvecheng-inhand-turn") > 0 and
      table.find(data.tos, function(p)
        return table.contains(p:getTableMark("@@tj350__lvecheng-turn"), player.id)
      end)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- AI：手里的【杀】多于本阶段还能出的次数时，对攻击范围内手牌最少的敌人发动（先于出杀）。
tj350__lvecheng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local n = #table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    if n < 2 and not (n == 1 and player:usedCardTimes("slash", Player.HistoryPhase) > 0) then return end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and player:inMyAttackRange(p) and
        (not best or p:getHandcardNum() < best:getHandcardNum()) then
        best = p
      end
    end
    if not best then return end
    return { {}, { best } }, 300
  end,
})

return tj350__lvecheng
