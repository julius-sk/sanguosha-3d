-- General: tj081__shiguoyuan (势国渊)  Skill: 清蹈
-- adapted from mobile/pkg/mobile_bingshi/skills/qingdao.lua (FreeKill community package, GPL-3.0)

local tj081__qingdao = fk.CreateSkill {
  name = "tj081__qingdao",
}

Fk:loadTranslationTable{
  ["tj081__qingdao"] = "清蹈",
  [":tj081__qingdao"] = "当其他角色对你使用的伤害类牌结算结束后，若你因/未因此牌受到伤害，你可以选择一项：1.从牌堆或弃牌堆中获得一张【闪】/【杀】；2.弃置一名角色区域内的一张牌/使用一张手牌（无距离限制）。",

  ["tj081__qingdao_slash"] = "获得一张【杀】",
  ["tj081__qingdao_use"] = "使用一张手牌",
  ["tj081__qingdao_jink"] = "获得一张【闪】",
  ["tj081__qingdao_discard"] = "弃置一名角色区域里一张牌",
  ["#tj081__qingdao-invoke"] = "清蹈：你可选择一项执行",
  ["#tj081__qingdao-use"] = "清蹈：你可使用一张手牌（无距离限制）",
  ["#tj081__qingdao-discard"] = "清蹈：请选择 %dest 区域里的一张牌弃置",

}

tj081__qingdao:addEffect(fk.CardUseFinished, {
  can_trigger = function(self, event, target, player, data)
    return
      target ~= player and
      data.card.is_damage_card and
      player:hasSkill(tj081__qingdao.name) and
      table.contains(data.tos, player)
  end,
  on_cost = function(self, event, target, player, data)
    ---@type string
    local skillName = tj081__qingdao.name
    local room = player.room
    local choices = { "tj081__qingdao_slash", "tj081__qingdao_use", "Cancel" }
    local allChoices = table.simpleClone(choices)
    if data.damageDealt and data.damageDealt[player] then
      choices = { "tj081__qingdao_jink", "tj081__qingdao_discard", "Cancel" }
      allChoices = table.simpleClone(choices)
      if not table.find(room.alive_players, function(p) return not p:isAllNude() end) then
        table.remove(choices, 2)
      end
    else
      if player:isKongcheng() then
        table.remove(choices, 2)
      end
    end

    local choice = player.room:askToChoice(
      player,
      {
        choices = choices,
        skill_name = skillName,
        prompt = "#tj081__qingdao-invoke",
        all_choices = allChoices,
      }
    )

    if choice == "Cancel" then
      return false
    end

    local effectData
    if choice == "tj081__qingdao_use" then
      local use = room:askToUseRealCard(
        player,
        {
          pattern = ".|.|.|hand",
          skill_name = skillName,
          prompt = "#tj081__qingdao-use",
          skip = true,
          extra_data = {
            bypass_distances = true,
          }
        }
      )

      if not use then
        return false
      end

      effectData = use
    elseif choice == "tj081__qingdao_discard" then
      local targets = table.filter(room.alive_players, function(p) return not p:isAllNude() end)
      if #targets == 0 then
        return false
      end

      local tos = room:askToChoosePlayers(
        player,
        {
          min_num = 1,
          max_num = 1,
          targets = targets,
          skill_name = skillName,
        }
      )

      if #tos == 0 then
        return false
      end

      effectData = tos
    end

    event:setCostData(self, { choice = choice, data = effectData })
    return true
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj081__qingdao.name
    local room = player.room
    local choice = event:getCostData(self).choice

    local getCardFromTwoPiles = function(pattern)
      for _, pile in ipairs({ "drawPile", "discardPile" }) do
        local cardIds = room:getCardsFromPileByRule(pattern, 1, pile)
        if #cardIds > 0 then
          room:obtainCard(player, cardIds[1], false, fk.ReasonPrey, player, skillName)
          break
        end
      end
    end
    if choice == "tj081__qingdao_slash" then
      getCardFromTwoPiles("slash")
    elseif choice == "tj081__qingdao_jink" then
      getCardFromTwoPiles("jink")
    elseif choice == "tj081__qingdao_use" then
      local use = event:getCostData(self).data
      room:useCard(use)
    else
      local to = event:getCostData(self).data[1]
      if not to:isAlive() or to:isAllNude() then
        return false
      end

      local id = room:askToChooseCard(
        player,
        {
          target = to,
          flag = "hej",
          skill_name = skillName,
          prompt = "#tj081__qingdao-discard::" .. to.id,
        }
      )

      room:throwCard(id, skillName, to, player)
    end
  end,
})

-- AI：受伤时优先弃敌人一张牌，否则拿闪；未受伤时拿一张杀（「使用一张手牌」交给默认出牌太不可控，不选）
tj081__qingdao:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj081__qingdao_discard") and table.find(ai.room.alive_players, function(p)
      return ai:isEnemy(p) and not p:isNude()
    end) then
      return { "tj081__qingdao_discard" }, 1
    end
    for _, c in ipairs({ "tj081__qingdao_jink", "tj081__qingdao_slash" }) do
      if table.contains(choices, c) then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})
tj081__qingdao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("he") > n then best, n = p, #p:getCardIds("he") end
    end
    if not best then
      best = table.find(ai:getEnabledTargets(), function(p) return ai:isFriend(p) and #p:getCardIds("j") > 0 end)
    end
    if not best then
      best = table.find(ai:getEnabledTargets(), function(p) return not ai:isFriend(p) end)
    end
    return best and { best } or {}, 1
  end,
})

return tj081__qingdao
