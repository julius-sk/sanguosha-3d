-- General: 谋陆绩 (tj244__mouluji) / Skill: 遗礼
-- 原创实现。判断：「移去1个橘」移去的是你自己的“橘”；目标可以是任意角色（包括你）。
local yili = fk.CreateSkill {
  name = "tj244__yili",
}

Fk:loadTranslationTable{
  ["tj244__yili"] = "遗礼",
  [":tj244__yili"] = "出牌阶段限三次，你可以失去1点体力或移去1个“橘”或弃置两张相同点数的牌，令一名角色获得1个“橘”。",

  ["#tj244__yili"] = "遗礼：选择代价和一名角色，令其获得1个“橘”（选两张点数相同的牌则为弃牌）",
  ["tj244__yili_hp"] = "失去1点体力",
  ["tj244__yili_orange"] = "移去1个“橘”",
  ["tj244__yili_discard"] = "弃置两张相同点数的牌",
}

local MARK = "@tj244__orange"

yili:addEffect("active", {
  anim_type = "support",
  prompt = "#tj244__yili",
  interaction = function(self, player)
    local choices = { "tj244__yili_hp" }
    if player:getMark(MARK) > 0 then table.insert(choices, "tj244__yili_orange") end
    table.insert(choices, "tj244__yili_discard")
    return UI.ComboBox { choices = choices, all_choices = { "tj244__yili_hp", "tj244__yili_orange", "tj244__yili_discard" } }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(yili.name, Player.HistoryPhase) < 3
  end,
  target_num = 1,
  card_filter = function(self, player, to_select, selected)
    if self.interaction.data ~= "tj244__yili_discard" or #selected >= 2 or player:prohibitDiscard(to_select) then
      return false
    end
    return #selected == 0 or Fk:getCardById(selected[1]).number == Fk:getCardById(to_select).number
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  feasible = function(self, player, selected, selected_cards)
    if #selected ~= 1 then return false end
    if self.interaction.data == "tj244__yili_discard" then return #selected_cards == 2 end
    if self.interaction.data == "tj244__yili_orange" then return #selected_cards == 0 and player:getMark(MARK) > 0 end
    return #selected_cards == 0 and self.interaction.data == "tj244__yili_hp"
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local to = effect.tos[1]
    local choice = self.interaction.data
    if choice == "tj244__yili_discard" then
      room:throwCard(effect.cards, yili.name, player, player)
    elseif choice == "tj244__yili_orange" then
      room:removePlayerMark(player, MARK, 1)
    else
      room:loseHp(player, 1, yili.name)
    end
    if not to.dead then room:addPlayerMark(to, MARK, 1) end
  end,
})

-- AI：只给己方（含自己）“橘”，优先“橘”最少的；代价优先弃两张同点数的不值钱手牌，
-- 体力≥3 且对方没有“橘”时才失去体力；不做“移去自己的橘”（只是挪位置）。
yili:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 2,
  think = function(self, ai)
    local player = ai.player
    local to
    for _, p in ipairs(ai.room.alive_players) do
      if ai:isFriend(p) and (not to or p:getMark(MARK) < to:getMark(MARK) or
        (p:getMark(MARK) == to:getMark(MARK) and p.hp < to.hp)) then
        to = p
      end
    end
    if not to or to:getMark(MARK) >= 3 then return end
    -- 找两张同点数、不值钱的手牌
    local hand = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName ~= "peach" and not player:prohibitDiscard(id)
    end)
    ai:sortCards(hand, "keep_value")
    local pair
    for i = 1, #hand do
      for j = i + 1, #hand do
        if not pair and Fk:getCardById(hand[i]).number == Fk:getCardById(hand[j]).number then
          pair = { hand[i], hand[j] }
        end
      end
    end
    if pair then
      return { pair, { to }, "tj244__yili_discard" }, 100
    end
    if player.hp >= 3 and to:getMark(MARK) == 0 and player:usedSkillTimes(yili.name, Player.HistoryPhase) == 0 then
      return { {}, { to }, "tj244__yili_hp" }, 50
    end
  end,
})

return yili
