-- 刘封 (tj130__liufeng) / 夺郡 (tj130__duojun)
-- original

local tj130__duojun = fk.CreateSkill {
  name = "tj130__duojun",
}

Fk:loadTranslationTable{
  ["tj130__duojun"] = "夺郡",
  [":tj130__duojun"] = "你可以于以下时机使用一张“逆”牌（无距离次数限制）：①当你受到伤害后；②有角色濒死的回合结束后；③有角色失去最后一张手牌后。若此“逆”牌造成了伤害，你可以将场上一张牌当作“逆”插入“逆”牌中的任意位置。",

  ["#tj130__duojun-use"] = "夺郡：你可以使用一张“逆”（无距离次数限制）",
  ["#tj130__duojun-choose"] = "夺郡：你可以将场上一张牌置为“逆”",
}

local PILE = "tj130__xiansi_ni"

local spec = {
  anim_type = "offensive",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = player:getPile(PILE)
    local use = room:askToUseRealCard(player, {
      pattern = ids,
      skill_name = tj130__duojun.name,
      prompt = "#tj130__duojun-use",
      expand_pile = ids,
      extra_data = {
        expand_pile = ids,
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
      },
      cancelable = true,
      skip = true,
    })
    if use then
      event:setCostData(self, { use = use })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = event:getCostData(self).use
    use.extraUse = true
    room:useCard(use)
    if not use.damageDealt or player.dead or #player:getPile(PILE) >= 3 then return end
    local targets = table.filter(room.alive_players, function(p)
      return #p:getCardIds("ej") > 0
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj130__duojun-choose",
      skill_name = tj130__duojun.name,
      cancelable = true,
    })
    if #tos == 0 then return end
    local id = room:askToChooseCard(player, {
      target = tos[1],
      flag = "ej",
      skill_name = tj130__duojun.name,
    })
    if id then
      player:addToPile(PILE, id, true, tj130__duojun.name)
    end
  end,
}

local function hasNi(player)
  return player:hasSkill(tj130__duojun.name) and #player:getPile(PILE) > 0
end

tj130__duojun:addEffect(fk.Damaged, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and hasNi(player)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj130__duojun:addEffect(fk.TurnEnd, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return hasNi(player) and
      #player.room.logic:getEventsOfScope(GameEvent.Dying, 1, Util.TrueFunc, Player.HistoryTurn) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj130__duojun:addEffect(fk.AfterCardsMove, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    if not hasNi(player) then return false end
    for _, move in ipairs(data) do
      if move.from and move.from:isKongcheng() then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            return true
          end
        end
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- AI: using the "ni" card goes through the engine's userealcard_skill AI (best-benefit card/target).
-- Taking a board card (single askToChooseCard is random): only from an enemy with equipment and no
-- judge cards, or a friend with judge cards and no equipment.
tj130__duojun:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    for _, p in ipairs(ai:getEnabledTargets()) do
      local e, j = #p:getCardIds("e"), #p:getCardIds("j")
      if (ai:isEnemy(p) and e > 0 and j == 0) or (ai:isFriend(p) and j > 0 and e == 0) then
        return { p }, 1
      end
    end
    return {}, 0
  end,
})

return tj130__duojun
