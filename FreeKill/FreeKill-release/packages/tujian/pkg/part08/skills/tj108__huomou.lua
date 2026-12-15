-- General: 界诸葛亮 (tj108__jiezhugeliang) / Skill: 火谋 (tj108__huomou)
-- 图鉴原创；转化部分同标准版「火计」（standard huoji），代替弃牌用【火攻】自带的 extra_effect 钩子
local huomou = fk.CreateSkill {
  name = "tj108__huomou",
}

Fk:loadTranslationTable{
  ["tj108__huomou"] = "火谋",
  [":tj108__huomou"] = "你可以将一张红色手牌当【火攻】使用；你可以观看牌堆顶的4张牌，选择其中一张代替火攻需弃置的牌，其余的牌放回牌堆顶。",

  ["#tj108__huomou"] = "火谋：将一张红色手牌当【火攻】使用",
  ["#tj108__huomou-top"] = "火谋：你可以观看牌堆顶的4张牌，用其中一张代替【火攻】需弃置的牌",
  ["#tj108__huomou-pick"] = "火谋：选择一张%arg牌代替【火攻】需弃置的牌（没有合适的可取消）",
}

huomou:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "fire_attack",
  prompt = "#tj108__huomou",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).color == Card.Red and
      table.contains(player:getHandlyIds(), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("fire_attack")
    card.skillName = huomou.name
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})

-- 【火攻】询问弃牌前的钩子：看牌堆顶 4 张，选一张与展示牌同花色的拿到手里并指定为要弃置的那张
local function hook(room, effect, showCard, params)
  local player = effect.from
  if not player or player.dead or not player:hasSkill(huomou.name) then return params end
  if not room:askToSkillInvoke(player, { skill_name = huomou.name, prompt = "#tj108__huomou-top" }) then return params end
  local ids = room:getNCards(4)
  local ok = table.filter(ids, function(id) return Fk:getCardById(id).suit == showCard.suit end)
  if #ok == 0 then
    room:viewCards(player, { cards = ids, skill_name = huomou.name })
    return params
  end
  local chosen = room:askToCards(player, {
    min_num = 1, max_num = 1, include_equip = false,
    pattern = tostring(Exppattern{ id = ok }),
    expand_pile = ids,
    skill_name = huomou.name,
    prompt = "#tj108__huomou-pick:::" .. showCard:getSuitString(true),
    cancelable = true,
  })
  if #chosen == 0 then return params end
  room:obtainCard(player, chosen[1], true, fk.ReasonJustMove, player, huomou.name)
  if table.contains(player:getCardIds("h"), chosen[1]) then
    params.pattern = tostring(Exppattern{ id = { chosen[1] } })
    params.cancelable = false
  end
  return params
end

huomou:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(huomou.name) and data.card.trueName == "fire_attack"
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.extra_effect = data.extra_data.extra_effect or {}
    data.extra_data.extra_effect.tj108__huomou = hook
  end,
})

-- AI：出牌阶段用最不值钱的红色手牌对有手牌的敌人用【火攻】（体力低的优先）；看牌堆顶总是看，有同花色就用它弃
huomou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local reds = ai:getEnabledCards()
    if #reds == 0 then return nil end
    ai:sortCards(reds, "keep_value")
    local id = reds[1]
    ai:selectCard(id, true)
    local best, best_v = nil, 0
    for _, t in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(t) and not t:isKongcheng() then
        local v = 100 - 10 * t.hp
        if v > best_v then best, best_v = { { id }, { t } }, v end
      end
    end
    ai:unSelectAllTargets()
    ai:selectCard(id, false)
    return best, best_v
  end,
})
huomou:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
huomou:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return huomou
