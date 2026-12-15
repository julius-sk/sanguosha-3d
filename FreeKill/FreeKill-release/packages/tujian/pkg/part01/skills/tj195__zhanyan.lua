-- General: tj195__mouluxun (谋陆逊)  Skill: tj195__zhanyan (绽炎)
-- adapted from tenyear/pkg/tenyear_mou/skills/zhanyan.lua (GPL-3.0)

local tj195__zhanyan = fk.CreateSkill {
  name = "tj195__zhanyan",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj195__zhanyan"] = "绽炎",
  [":tj195__zhanyan"] = "限定技，出牌阶段，你可以选择任意名处于连环状态的其他角色并回复等量体力，这些角色同时展示一张手牌，你可以弃置与展示牌花色相同的牌，对对应的角色造成1点火焰伤害。若这些角色均因此受到伤害，重复此流程。当你于此流程中失去牌后，摸等量的牌。",

  ["#tj195__zhanyan"] = "绽炎：选择任意名处于连环状态的其他角色，回复等量体力，令这些角色同时展示一张手牌",
  ["#tj195__zhanyan-choose"] = "绽炎：令任意名横置的角色同时展示一张手牌，你可以弃置同花色牌对其火焰造成伤害",
  ["#tj195__zhanyan-display"] = "绽炎：请选择一张手牌展示",
  ["#tj195__zhanyan-discard"] = "绽炎：弃置对应花色的牌，对对应角色造成火焰伤害",

}

tj195__zhanyan:addEffect("active", {
  prompt = "#tj195__zhanyan",
  card_num = 0,
  min_target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj195__zhanyan.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return to_select ~= player and to_select.chained
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = tj195__zhanyan.name
    local player = effect.from
    -- changed from the tenyear version: choose chained players first, recover that much HP
    local targets = table.simpleClone(effect.tos)
    room:sortByAction(targets)
    if player:isWounded() then
      room:recover{
        who = player,
        num = math.min(#targets, player.maxHp - player.hp),
        recoverBy = player,
        skillName = skillName,
      }
      if player.dead then return end
    end
    local currentEvent = room.logic:getCurrentEvent()
    currentEvent:addCleaner(function()
      room:setPlayerMark(player, "tj195__zhanyan_effect", 0)
    end)

    local victimList
    local endId = nil
    repeat
      endId = room.logic.current_event_id
      room:setPlayerMark(player, "tj195__zhanyan_effect", 1)
      victimList = {}
      local realTargets = table.filter(targets, function(p) return p:isAlive() and not p:isKongcheng() end)
      if #realTargets == 0 then
        return false
      end

      room:sortByAction(realTargets)
      local results = room:askToJointCards(
        player,
        {
          players = realTargets,
          min_num = 1,
          max_num = 1,
          skill_name = skillName,
          prompt = "#tj195__zhanyan-display",
          cancelable = false,
        }
      )

      local suitsDisplayed = {}
      local suitsMapper = {}
      for p, ids in pairs(results) do
        local suitStr = Fk:getCardById(ids[1]):getSuitString()
        table.insertIfNeed(suitsDisplayed, suitStr)
        suitsMapper[p] = suitStr
        p:showCards(ids)
      end

      if not player:isAlive() then
        return false
      end

      local toThrow = room:askToDiscard(
        player,
        {
          min_num = 1,
          max_num = player:getHandcardNum(),
          pattern = ".|.|" .. table.concat(suitsDisplayed, ","),
          include_equip = true,
          skill_name = skillName,
          prompt = "#tj195__zhanyan-discard",
        }
      )

      if #toThrow == 0 then
        return false
      end

      local suitsDiscarded = {}
      for _, id in ipairs(toThrow) do
        table.insertIfNeed(suitsDiscarded, Fk:getCardById(id):getSuitString())
      end

      for _, p in ipairs(realTargets) do
        if table.contains(suitsDiscarded, suitsMapper[p]) and p:isAlive() then
          room:damage{
            from = player,
            to = p,
            damage = 1,
            damageType = fk.FireDamage,
            skillName = skillName,
          }
        end
      end

      room.logic:getActualDamageEvents(1, function(e)

        local damage = e.data
        if damage.from == player and damage.skillName == skillName and table.contains(targets, damage.to) then
          table.insertIfNeed(victimList, damage.to)
        end

        return false
      end, nil, endId)
    until #victimList ~= #targets or not player:isAlive()
  end,
})

tj195__zhanyan:addEffect(fk.AfterCardsMove, {
  is_delay_effect = true,
  mute = true,
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return
      player:getMark("tj195__zhanyan_effect") > 0 and
      player:getMark("tj195__zhanyan_effect") < 21 and
      table.find(data, function(move)
        return
          move.from == player and
          not not table.find(move.moveInfo, function(info)
            return
              table.contains({ Card.PlayerHand, Card.PlayerEquip }, info.fromArea) and
              (
                move.to ~= move.from or
                not table.contains({ Card.PlayerHand, Card.PlayerEquip }, move.toArea)
              )
          end)
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "tj195__zhanyan_effect")

    local drawNum = 0
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if
            table.contains({ Card.PlayerHand, Card.PlayerEquip }, info.fromArea) and
            (
              move.to ~= move.from or
              not table.contains({ Card.PlayerHand, Card.PlayerEquip }, move.toArea)
            )
          then
            drawNum = drawNum + 1
          end
        end
      end
    end

    player:drawCards(drawNum, tj195__zhanyan.name)
  end,
})

-- AI：只选处于连环状态、有手牌的敌人；两名以上，或一名但自己受伤/对方只剩 1 点体力时发动。
-- 弃牌：每种可弃的花色弃一张最不值钱的（弃掉的牌会摸回来）。
tj195__zhanyan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local tos = table.filter(ai:getEnabledTargets(), function(p)
      return ai:isEnemy(p) and not p:isKongcheng()
    end)
    if #tos == 0 then return nil end
    if #tos == 1 and not (ai.player:isWounded() or tos[1].hp <= 1) then return nil end
    return { {}, tos }, 100 * #tos
  end,
})
tj195__zhanyan:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local ret, suits = {}, {}
    for _, id in ipairs(cards) do
      local s = Fk:getCardById(id).suit
      if not suits[s] then
        suits[s] = true
        table.insert(ret, id)
      end
    end
    return ret, 1
  end,
})

return tj195__zhanyan
