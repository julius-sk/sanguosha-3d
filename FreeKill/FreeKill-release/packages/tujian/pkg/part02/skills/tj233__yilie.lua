-- General: 周处 (tj233__zhouchu) / Skill: 义烈 (tj233__yilie)
-- original
local yilie = fk.CreateSkill{
  name = "tj233__yilie",
}

Fk:loadTranslationTable{
  ["tj233__yilie"] = "义烈",
  [":tj233__yilie"] = "出牌阶段每名角色限一次，你可以弃置两张牌对一名角色造成一点雷电伤害，若这两张牌：①颜色相同，你获得一点护甲 ②类别相同，将牌堆一张装备牌置于你的装备区 ③字数相同，本回合内你的攻击范围、使用【杀】的限制次数+1。",

  ["#tj233__yilie"] = "义烈：弃置两张牌，对一名角色造成1点雷电伤害（每阶段每名角色限一次）",
  ["@tj233__yilie_buff-turn"] = "义烈 范围/杀+",
}

yilie:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj233__yilie",
  card_num = 2,
  target_num = 1,
  can_use = function(self, player)
    return #player:getCardIds("he") > 1
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < 2 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and #selected_cards == 2 and
      not table.contains(player:getTableMark("tj233__yilie_targets-phase"), to_select.id)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    room:addTableMarkIfNeed(player, "tj233__yilie_targets-phase", to.id)
    local c1, c2 = Fk:getCardById(effect.cards[1]), Fk:getCardById(effect.cards[2])
    local same_color = c1.color ~= Card.NoColor and c1.color == c2.color
    local same_type = c1.type == c2.type
    local same_length = c1:getNameLength() == c2:getNameLength()
    room:throwCard(effect.cards, yilie.name, player, player)
    if not to.dead then
      room:damage{
        from = player,
        to = to,
        damage = 1,
        damageType = fk.ThunderDamage,
        skillName = yilie.name,
      }
    end
    if player.dead then return end
    if same_color then
      room:changeShield(player, 1)
    end
    if same_type and not player.dead then
      local ids = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).type == Card.TypeEquip and player:canMoveCardIntoEquip(id, false)
      end)
      if #ids > 0 then
        room:moveCardIntoEquip(player, table.random(ids), yilie.name, false, player)
      end
    end
    if same_length and not player.dead then
      room:addPlayerMark(player, "@tj233__yilie_buff-turn", 1)
    end
  end,
})

yilie:addEffect("atkrange", {
  correct_func = function(self, from, to)
    return from:getMark("@tj233__yilie_buff-turn")
  end,
})

yilie:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and scope == Player.HistoryPhase then
      return player:getMark("@tj233__yilie_buff-turn")
    end
  end,
})

-- AI: two cheap cards (no peach) for 1 thunder damage on an enemy; prefer pairs that also trigger a bonus
yilie:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    ai:sortCards(cards, "keep_value")
    cards = table.slice(cards, 1, 5)
    local best, best_val = nil, 0
    for i = 1, #cards - 1 do
      for j = i + 1, #cards do
        local c1, c2 = Fk:getCardById(cards[i]), Fk:getCardById(cards[j])
        local bonus = 0
        if c1.color ~= Card.NoColor and c1.color == c2.color then bonus = bonus + 60 end
        if c1.type == c2.type and #player:getCardIds("e") < 4 then bonus = bonus + 40 end
        if c1:getNameLength() == c2:getNameLength() then bonus = bonus + 10 end
        ai:selectCard(cards[i], true)
        ai:selectCard(cards[j], true)
        for _, p in ipairs(ai:getEnabledTargets()) do
          if ai:isEnemy(p) then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:throwCard({ cards[i], cards[j] }, self.skill_name, player, player)
              logic:damage { from = player, to = p, damage = 1, damageType = fk.ThunderDamage, skillName = self.skill_name }
            end) + bonus
            if v > best_val then best, best_val = { { cards[i], cards[j] }, { p } }, v end
          end
        end
        ai:unSelectAllTargets()
        ai:selectCard(cards[j], false)
        ai:selectCard(cards[i], false)
      end
    end
    return best, best_val
  end,
})

return yilie
