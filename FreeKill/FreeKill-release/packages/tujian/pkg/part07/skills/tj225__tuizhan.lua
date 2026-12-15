-- General: 谋孙休 (tj225__mousunxiu) / Skill: 推盏 (tj225__tuizhan)
-- 图鉴原创
local tuizhan = fk.CreateSkill{
  name = "tj225__tuizhan",
}

Fk:loadTranslationTable{
  ["tj225__tuizhan"] = "推盏",
  [":tj225__tuizhan"] = "出牌阶段限一次，你可以视为使用一张以任意名角色为目标的【五谷丰登】，结算后所有非目标角色依次可以将一张装备牌当【杀】对其中一名目标角色使用（无距离限制）。",

  ["#tj225__tuizhan"] = "推盏：选择任意名角色，视为对他们使用【五谷丰登】",
  ["#tj225__tuizhan-slash"] = "推盏：你可以将一张装备牌当【杀】对一名【五谷丰登】的目标使用",
}

tuizhan:addEffect("active", {
  anim_type = "control",
  prompt = "#tj225__tuizhan",
  card_num = 0,
  min_target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tuizhan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    local card = Fk:cloneCard("amazing_grace")
    card.skillName = tuizhan.name
    return not player:isProhibited(to_select, card)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local tos = table.simpleClone(effect.tos)
    room:sortByAction(tos)
    local use = room:useVirtualCard("amazing_grace", nil, player, tos, tuizhan.name)
    if not use then return end
    local targets = table.filter(use.tos or tos, function(p) return not p.dead end)
    for _, p in ipairs(room:getAlivePlayers()) do
      if #targets == 0 then break end
      if not p.dead and not table.contains(use.tos or tos, p) then
        local equips = table.filter(p:getCardIds("he"), function(id)
          return Fk:getCardById(id).type == Card.TypeEquip
        end)
        local slash = Fk:cloneCard("slash")
        slash.skillName = tuizhan.name
        local valid = table.filter(targets, function(q)
          return q ~= p and not q.dead and p:canUseTo(slash, q, { bypass_distances = true, bypass_times = true })
        end)
        if #equips > 0 and #valid > 0 then
          local to, ids = room:askToChooseCardsAndPlayers(p, {
            min_num = 1, max_num = 1, min_card_num = 1, max_card_num = 1,
            targets = valid,
            pattern = tostring(Exppattern{ id = equips }),
            skill_name = tuizhan.name,
            prompt = "#tj225__tuizhan-slash",
            cancelable = true,
          })
          if #to > 0 and #ids > 0 then
            room:useVirtualCard("slash", ids, p, to, tuizhan.name, true)
          end
        end
        targets = table.filter(targets, function(q) return not q.dead end)
      end
    end
  end,
})

-- 出牌：只让自己和友方拿五谷（敌人成为非目标后只能拿装备当杀，代价是一张装备）
tuizhan:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 6,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isFriend(p) end)
    if #tos < 2 then return nil, 0 end
    return { {}, tos }, 50 * #tos
  end,
})
-- 非目标角色：用手牌里的装备（没有就用坐骑）当杀打敌方目标
tuizhan:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    if not table.find(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end) then return nil, 0 end
    local cards = ai:getEnabledCards()
    local id = table.find(cards, function(c) return table.contains(ai.player:getCardIds("h"), c) end) or
      table.find(cards, function(c)
        local t = Fk:getCardById(c).sub_type
        return t == Card.SubtypeOffensiveRide or t == Card.SubtypeDefensiveRide
      end)
    if not id then return nil, 0 end
    return { id }, 1
  end,
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p.hp < best.hp) then best = p end
    end
    if not best then return nil, 0 end
    return { best }, 1
  end,
})

return tuizhan
