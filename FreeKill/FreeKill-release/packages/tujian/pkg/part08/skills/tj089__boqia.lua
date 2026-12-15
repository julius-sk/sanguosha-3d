-- General: 荀勖 (tj089__xunxu)
-- Skill: 博洽 (tj089__boqia)
-- adapted from tenyear/pkg/tenyear_yj/skills/boqia.lua

local tj089__boqia = fk.CreateSkill {
  name = "tj089__boqia",
}

Fk:loadTranslationTable {
  ["tj089__boqia"] = "博洽",
  [":tj089__boqia"] = "每回合限一次，你可以将三张牌当一张基本牌或非伤害普通锦囊牌使用，若这三张牌的花色或类别均不同，此牌结算后，你令一名角色将手牌调整至其体力上限，然后此技能可再次发动（每回合每种牌名限一次）。",

  ["#tj089__boqia"] = "博洽：将三张牌当一张基本牌或非伤害普通锦囊牌使用",
  ["#tj089__boqia-choose"] = "博洽：令一名角色将手牌调整至其体力上限",

}

tj089__boqia:addEffect("viewas", {
  prompt = "#tj089__boqia",
  max_turn_use_time = 1,
  pattern = ".",
  handly_pile = true,
  filter_pattern = {
    min_num = 3,
    max_num = 3,
    pattern = ".",
  },
  interaction_helper = function(self, player, selected_cards)
    local all_names, tricks = {}, {}
    for _, card in ipairs(Fk.cards) do
      if not table.contains(Fk:currentRoom().disabled_packs, card.package.name) and not card.is_derived then
        if card.type == Card.TypeBasic then
          table.insertIfNeed(all_names, card.name)
        elseif not card.is_damage_card and card:isCommonTrick() then
          table.insertIfNeed(tricks, card.name)
        end
      end
    end
    all_names = table.connect(all_names, tricks)
    local names = player:getViewAsCardNames(tj089__boqia.name, all_names, selected_cards, player:getTableMark("tj089__boqia-turn"))
    if #names > 0 then
      return UI.CardNameBox { choices = names, all_choices = all_names }
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 3 or not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj089__boqia.name, cards)
  end,
  before_use = function(self, player, use)
    player.room:addTableMark(player, "tj089__boqia-turn", use.card.trueName)
    local cards = use.card.subcards
    if #cards == 3 then
      local card1 = Fk:getCardById(cards[1], true)
      local card2 = Fk:getCardById(cards[2], true)
      local card3 = Fk:getCardById(cards[3], true)
      if (card1.type ~= card2.type and card2.type ~= card3.type and card3.type ~= card1.type) or
        (card1.suit ~= card2.suit and card2.suit ~= card3.suit and card3.suit ~= card1.suit) then
        use.extra_data = use.extra_data or {}
        use.extra_data.tj089__boqia = player
      end
    end
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
  enabled_at_nullification = function(self, player, data)
    return #player:getHandlyIds() + #player:getCardIds("e") > 2 and
      not table.contains(player:getTableMark("tj089__boqia-turn"), "nullification")
  end
}, { check_effect_limit = true })


tj089__boqia:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and data.extra_data and data.extra_data.tj089__boqia == player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = tj089__boqia.name,
      prompt = "#tj089__boqia-choose",
      cancelable = false,
    })[1]
    local x = to:getHandcardNum() - to.maxHp
    if x > 0 then
      room:askToDiscard(to, {
        min_num = x,
        max_num = x,
        include_equip = false,
        skill_name = tj089__boqia.name,
        cancelable = false,
      })
    elseif x < 0 then
      to:drawCards(-x, tj089__boqia.name)
    end
    if not player.dead then
      player:clearSkillHistory(tj089__boqia.name)
    end
  end,
})

-- AI：出牌阶段只在能凑出三张花色或类别各不相同的牌、且结算后补牌给自己有赚时用（桃>顺手>过河>无中）；
-- 调整手牌时选「队友缺得最多 / 敌人超得最多」的角色。响应交给引擎默认方案。
tj089__boqia:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local p = ai.player
    local pool = table.filter(table.connect(p:getHandlyIds(), p:getCardIds("e")), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    ai:sortCards(pool, "keep_value")
    pool = table.slice(pool, 1, 9)
    local pick
    for i = 1, #pool - 2 do
      for j = i + 1, #pool - 1 do
        for k = j + 1, #pool do
          if not pick then
            local a, b, c = Fk:getCardById(pool[i]), Fk:getCardById(pool[j]), Fk:getCardById(pool[k])
            if (a.type ~= b.type and b.type ~= c.type and a.type ~= c.type) or
              (a.suit ~= b.suit and b.suit ~= c.suit and a.suit ~= c.suit) then
              pick = { pool[i], pool[j], pool[k] }
            end
          end
        end
      end
    end
    if not pick then return nil end
    local in_hand = #table.filter(pick, function(id) return table.contains(p:getCardIds("h"), id) end)
    if p:getHandcardNum() - in_hand >= p.maxHp then return nil end
    local used = p:getTableMark("tj089__boqia-turn")
    for _, name in ipairs({ "peach", "snatch", "dismantlement", "ex_nihilo" }) do
      if not table.contains(used, name) and Fk.all_card_types[name] then
        local card = Fk:cloneCard(name)
        card.skillName = self.skill_name
        card:addSubcards(pick)
        if p:canUse(card) and not p:prohibitUse(card) then
          if name == "peach" then
            if p:isWounded() then return { pick, {}, name }, 100 end
          elseif name == "ex_nihilo" then
            return { pick, {}, name }, 80
          else
            for _, t in ipairs(ai.room:getOtherPlayers(p, false)) do
              if ai:isEnemy(t) and not t:isAllNude() and p:canUseTo(card, t) then return { pick, { t }, name }, 80 end
            end
          end
        end
      end
    end
    return nil
  end,
})
tj089__boqia:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_v = ai.player, -99
    for _, q in ipairs(ai:getEnabledTargets()) do
      local d = q.maxHp - q:getHandcardNum()
      local v = ai:isFriend(q) and d or -d
      if v > best_v then best, best_v = q, v end
    end
    return { best }, 1
  end,
})

return tj089__boqia
