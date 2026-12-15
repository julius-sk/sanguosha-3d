-- General: tj315__simahui (司马徽)  Skill: 火计
-- adapted from tenyear/pkg/tenyear_huicui/skills/jianjie_huoji.lua (FreeKill community package, GPL-3.0)

local huoji = fk.CreateSkill {
  name = "tj315__huoji",
}

Fk:loadTranslationTable{
  ["tj315__huoji"] = "火计",
  ["#tj315__huoji-view"] = "火计：是否观看牌堆顶的四张牌，选择其中一张%arg牌代替【火攻】需弃置的牌？",
  ["#tj315__huoji-choose"] = "火计：你可以选择其中一张%arg牌代替【火攻】需弃置的牌（对 %dest 造成1点火焰伤害）",
  [":tj315__huoji"] = "每回合限三次，你可以将一张红色手牌当【火攻】使用；你可以观看牌堆顶的四张牌，选择其中一张代替火攻需弃置的牌，其余的牌放回牌堆顶。",
}

huoji:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "fire_attack",
  prompt = "#huoji",
  times = function(self, player)
    return 3 - player:usedSkillTimes(huoji.name, Player.HistoryTurn)
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|red|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local card = Fk:cloneCard("fire_attack")
    card.skillName = huoji.name
    card:addSubcard(cards[1])
    return card
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(huoji.name, Player.HistoryTurn) < 3
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
})

-- 你使用【火攻】时：可以观看牌堆顶的四张牌，选择其中一张代替需弃置的牌，其余的牌留在牌堆顶。
-- 代替的牌仍须与对方展示的牌花色相同。借用【火攻】牌效果里预留的 extra_effect 钩子（hook）。
huoji:addEffect(fk.PreCardEffect, {
  can_refresh = function(self, event, target, player, data)
    return data.from == player and player:hasSkill(huoji.name) and data.card.trueName == "fire_attack"
  end,
  on_refresh = function(self, event, target, player, data)
    data.extra_data = data.extra_data or {}
    data.extra_data.extra_effect = data.extra_data.extra_effect or {}
    table.insert(data.extra_data.extra_effect, function(room, effect, showCard, params)
      local from, to = effect.from, effect.to
      if from.dead or to.dead or not from:hasSkill(huoji.name) then return params end
      local suit = showCard:getSuitString()
      if not room:askToSkillInvoke(from, {
        skill_name = huoji.name,
        prompt = "#tj315__huoji-view:::" .. suit,
      }) then return params end
      local top = room:getNCards(4)
      local ok = table.filter(top, function(id)
        return Fk:getCardById(id).suit == showCard.suit and showCard.suit ~= Card.NoSuit
      end)
      local chosen = {}
      if #ok > 0 then
        chosen = room:askToCards(from, {
          min_num = 1,
          max_num = 1,
          include_equip = false,
          skill_name = huoji.name,
          pattern = tostring(Exppattern{ id = ok }),
          prompt = "#tj315__huoji-choose::" .. to.id .. ":" .. suit,
          expand_pile = top,
          cancelable = true,
        })
      else
        room:viewCards(from, { cards = top, skill_name = huoji.name })
      end
      if #chosen == 0 then return params end
      room:moveCardTo(chosen, Card.DiscardPile, nil, fk.ReasonDiscard, huoji.name, nil, true, from)
      effect.extra_data.fire_attack_discard = chosen
      if not to.dead then
        room:damage{
          from = from,
          to = to,
          card = effect.card,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = "fire_attack_skill",
        }
      end
      -- 伤害已经结算：让原本的弃牌询问直接落空（没有可弃的牌且不可取消时不会弹出询问）
      local result = table.clone(params)
      result.pattern = ".|.|.|.|tj315__huoji_none"
      result.cancelable = false
      return result
    end)
  end,
})

-- 红色手牌当【火攻】：手牌 >= 3 时，挑收益最高的敌人
huoji:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    if player:getHandcardNum() < 3 then return nil end
    local cards = table.filter(ai:getEnabledCards(), function(id) return table.contains(player:getCardIds("h"), id) end)
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    local card = Fk:cloneCard("fire_attack")
    card.skillName = self.skill_name
    card:addSubcard(cards[1])
    local best, best_val = nil, 0
    for _, p in ipairs(ai.room.alive_players) do
      if ai:isEnemy(p) and not p:isKongcheng() and player:canUseTo(card, p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = { { cards[1] }, { p } }, v end
      end
    end
    return best, best_val
  end,
})
-- 火攻时看牌堆顶四张代替弃牌：目标是敌人就看，有同花色就用
huoji:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
huoji:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    local cards = ai:getEnabledCards()
    if not (to and ai:isEnemy(to)) or #cards == 0 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return huoji
