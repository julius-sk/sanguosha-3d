-- General: 界袁绍 (tj274__jieyuanshao) / Skill: 盟首
-- 原创实现。判断：
--   * 三项各自出牌阶段限一次，发动哪项在面板上选；
--   * ②【联军盛宴】用本包的 tj__alliance_feast（没有时用国战的 alliance_feast）；
--   * ③字数指两张牌牌名的字数；此【杀】可以指定至多该字数个目标（不能少于 1），点数视为两张牌中较大的；
--   * 每发动一项，此牌结算后你可以摸两张牌。
local mengshou = fk.CreateSkill {
  name = "tj274__mengshou",
}

Fk:loadTranslationTable{
  ["tj274__mengshou"] = "盟首",
  [":tj274__mengshou"] = "出牌阶段每项各限一次,你可以①将两张花色相同的牌当【万箭齐发】使用；②将两张点数相同的牌当【联军盛宴】使用；③将两张字数相同的牌当可以指定该字数个目标的【杀】使用（点数视为两牌中较大的点数）。你每发动一项可以摸两张牌。",

  ["tj274__mengshou_aa"] = "花色相同→万箭齐发",
  ["tj274__mengshou_feast"] = "点数相同→联军盛宴",
  ["tj274__mengshou_slash"] = "字数相同→杀",
  ["#tj274__mengshou"] = "盟首：选择一项，并选择两张符合条件的牌",
  ["#tj274__mengshou-draw"] = "盟首：你可以摸两张牌",
}

local OPTS = { "tj274__mengshou_aa", "tj274__mengshou_feast", "tj274__mengshou_slash" }

local function feastName()
  return Fk.all_card_types["tj__alliance_feast"] and "tj__alliance_feast" or "alliance_feast"
end

local function nameLen(id)
  return Fk:getCardById(id):getNameLength()
end

mengshou:addEffect("viewas", {
  anim_type = "offensive",
  prompt = "#tj274__mengshou",
  interaction = function(self, player)
    local used = player:getTableMark("tj274__mengshou-phase")
    local choices = table.filter(OPTS, function(o) return not table.contains(used, o) end)
    if #choices == 0 then return end
    return UI.ComboBox { choices = choices, all_choices = OPTS }
  end,
  card_filter = function(self, player, to_select, selected)
    if #selected >= 2 then return false end
    if #selected == 0 then return true end
    local a, b = Fk:getCardById(selected[1]), Fk:getCardById(to_select)
    local opt = self.interaction.data
    if opt == "tj274__mengshou_aa" then return a.suit == b.suit and a.suit ~= Card.NoSuit end
    if opt == "tj274__mengshou_feast" then return a.number == b.number end
    if opt == "tj274__mengshou_slash" then return nameLen(selected[1]) == nameLen(to_select) end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 2 or not self.interaction.data then return end
    local opt = self.interaction.data
    local name = opt == "tj274__mengshou_aa" and "archery_attack" or
      (opt == "tj274__mengshou_feast" and feastName() or "slash")
    local c = Fk:cloneCard(name)
    c.skillName = mengshou.name
    c:addSubcards(cards)
    if opt == "tj274__mengshou_slash" then
      c.number = math.max(Fk:getCardById(cards[1]).number, Fk:getCardById(cards[2]).number)
    end
    return c
  end,
  before_use = function(self, player, use)
    local opt = self.interaction.data
    player.room:addTableMark(player, "tj274__mengshou-phase", opt)
    use.extra_data = use.extra_data or {}
    use.extra_data.tj274__mengshou = true
    if opt == "tj274__mengshou_slash" then
      use.extraUse = false
    end
  end,
  after_use = function(self, player, use)
    if player.dead then return end
    if player.room:askToSkillInvoke(player, { skill_name = mengshou.name, prompt = "#tj274__mengshou-draw" }) then
      player:drawCards(2, mengshou.name)
    end
  end,
  enabled_at_play = function(self, player)
    return #player:getTableMark("tj274__mengshou-phase") < 3
  end,
  enabled_at_response = Util.FalseFunc,
})

mengshou:addEffect("targetmod", {
  extra_target_func = function(self, player, skill, card)
    if card and table.contains(card.skillNames, mengshou.name) and card.trueName == "slash" and #card.subcards == 2 then
      return math.max(Fk:getCardById(card.subcards[1]):getNameLength() - 1, 0)
    end
  end,
})

-- AI：逐项试（万箭/联军盛宴/多目标杀），子牌用两张最不值钱的配对牌（不用桃），按用牌收益择优；
-- 每项用完还能摸两张，所以给一个固定加成。
mengshou:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

mengshou:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 4,
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not spec then return end
    local player = ai.player
    local best, best_val = nil, 0
    for _, opt in ipairs(spec.choices or {}) do
      ai.handler:update("Interaction", "1", "update", opt)
      local cards = table.filter(ai:getEnabledCards(), function(id)
        return Fk:getCardById(id).trueName ~= "peach"
      end)
      ai:sortCards(cards, "keep_value")
      for i = 1, math.min(3, #cards) do
        ai:selectCard(cards[i], true)
        local seconds = table.filter(ai:getEnabledCards(), function(id)
          return id ~= cards[i] and Fk:getCardById(id).trueName ~= "peach"
        end)
        ai:sortCards(seconds, "keep_value")
        if #seconds > 0 then
          local pair = { cards[i], seconds[1] }
          ai:selectCard(seconds[1], true)
          local card = ai:getSelectedCard()
          local cost = (ai:getCardValue(pair[1], "keep_value") + ai:getCardValue(pair[2], "keep_value")) / 10
          if card then
            local n = 0
            for targets in self:searchTargetSelections(ai) do
              n = n + 1
              if n > 30 then break end
              local tos = targets
              if #tos == 0 and card.trueName == "archery_attack" then
                tos = ai.room:getOtherPlayers(player, false)
              end
              if #tos > 0 then
                local v = ai:getBenefitOfEvents(function(logic)
                  logic:useCard { from = player, tos = tos, card = card }
                end)
                if v == 0 and card.trueName ~= "archery_attack" and card.trueName ~= "slash" then v = 20 end
                v = v + 40 - cost
                if v > best_val then best, best_val = { pair, targets, opt }, v end
              end
            end
            if n == 0 and card.trueName == "archery_attack" then -- 无需选目标的万箭
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = player, tos = ai.room:getOtherPlayers(player, false), card = card }
              end) + 40 - cost
              if v > best_val then best, best_val = { pair, {}, opt }, v end
            end
            ai:unSelectAllTargets()
          end
          ai:selectCard(seconds[1], false)
        end
        ai:selectCard(cards[i], false)
      end
    end
    return best, best_val
  end,
})

return mengshou
