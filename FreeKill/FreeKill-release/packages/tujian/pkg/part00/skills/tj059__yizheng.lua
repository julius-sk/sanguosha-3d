-- General: 夏侯玄 (tj059__xiahouxuan)
-- Skill: 议政 (tj059__yizheng)
-- adapted from tenyear/pkg/tenyear_huicui/skills/yizhengx.lua (GPL-3.0)
local tj059__yizheng = fk.CreateSkill {
  name = "tj059__yizheng",
}

Fk:loadTranslationTable{
  ["tj059__yizheng"] = "议政",
  [":tj059__yizheng"] = "回合开始时，你可以与任意名其他角色各展示一张手牌，若这些牌的类别均相同，则你可以将这些牌交给其中一名角色，否则你弃置这些牌。",

  ["#tj059__yizheng-choose"] = "议政：与任意名其他角色同时展示一张手牌，若类别均相同则交给一名角色，否则全部弃置",
  ["#tj059__yizheng-ask"] = "议政：请展示一张手牌，若类别均相同则 %src 交给一名角色，否则弃置",
  ["#tj059__yizheng-give"] = "议政：将这些牌交给一名角色",
}

tj059__yizheng:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj059__yizheng.name) and
      not player:isKongcheng() and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return not p:isKongcheng()
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 10,
      targets = targets,
      skill_name = tj059__yizheng.name,
      prompt = "#tj059__yizheng-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getCostData(self).tos
    table.insert(targets, player)
    local result = room:askToJointCards(player, {
      players = targets,
      min_num = 1,
      max_num = 1,
      include_equip = false,
      cancelable = false,
      skill_name = tj059__yizheng.name,
      prompt = "#tj059__yizheng-ask:"..player.id,
    })
    local cards = {}
    for _, p in ipairs(targets) do
      local id = result[p][1]
      if not p.dead and table.contains(p:getCardIds("h"), id) then
        p:showCards(id)
        table.insertIfNeed(cards, id)
      end
    end
    local moves = {}
    if table.every(cards, function (id)
      return Fk:getCardById(id).type == Fk:getCardById(cards[1]).type
    end) then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room.alive_players,
        skill_name = tj059__yizheng.name,
        prompt = "#tj059__yizheng-give",
        cancelable = false,
      })[1]
      for p, ids in pairs(result) do
        if p ~= to and table.contains(p:getCardIds("h"), ids[1]) then
          table.insert(moves, {
            from = p,
            to = to,
            ids = ids,
            toArea = Card.PlayerHand,
            moveReason = fk.ReasonGive,
            skillName = tj059__yizheng.name,
            moveVisible = true,
            proposer = player,
          })
        end
      end
    else
      for p, ids in pairs(result) do
        if table.contains(p:getCardIds("h"), ids[1]) and (p ~= player or not player:prohibitDiscard(ids[1])) then
          table.insert(moves, {
            from = p,
            ids = ids,
            toArea = Card.DiscardPile,
            moveReason = fk.ReasonDiscard,
            skillName = tj059__yizheng.name,
            moveVisible = true,
            proposer = player,
          })
        end
      end
    end
    room:moveCards(table.unpack(moves))
  end,
})

-- AI：拉上所有有手牌的敌人（类别不同则大家各弃一张，自己只亏一张），敌人不到两个且自己手牌少于3张时不发动。
-- 类别相同时牌都交给自己。
tj059__yizheng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    if ai.data[4].num == 1 then
      if table.contains(targets, ai.player) then return { ai.player }, 1 end
      return { targets[1] }, 1
    end
    local enemies = table.filter(targets, function(p) return ai:isEnemy(p) end)
    if #enemies >= 2 or (#enemies == 1 and ai.player:getHandcardNum() >= 3) then return enemies, 1 end
    return {}, 0
  end,
})

return tj059__yizheng
