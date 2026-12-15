-- General: 孟获 (tj381__menghuo) / Skill: 蛮王 (tj381__manwang)
-- original；【毒】用用间篇的 es__poison（gamemode/pkg/espionage_cards，失去体力的原因名是 "poison"）；
-- 【南蛮入侵】无效的写法照 shzl/pkg/forest/skills/huoshou.lua (GPL-3.0)
-- 取舍：②③只能用手牌里的【毒】；④的「游戏外的【毒】」是现场印的牌（黑桃 4），进入弃牌堆后销毁（引擎的 MarkEnum.DestructIntoDiscard），不会洗回牌堆。
local manwang = fk.CreateSkill {
  name = "tj381__manwang",
}

Fk:loadTranslationTable{
  ["tj381__manwang"] = "蛮王",
  [":tj381__manwang"] = "①你不会因【毒】失去体力，【南蛮入侵】对你无效。②你可以将【毒】当无次数限制的【杀】或【酒】使用或打出。③出牌阶段限一次，你可以将一张【毒】当【南蛮入侵】使用。④当其他角色因你的【南蛮入侵】受到伤害后，其将一张游戏外的【毒】加入手牌。",

  ["#tj381__manwang"] = "蛮王：将一张【毒】当【杀】【酒】或【南蛮入侵】（出牌阶段限一次）使用或打出",
}

local SA = "tj381__manwang_sa-phase" -- 本阶段已用过③

manwang:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash,analeptic,savage_assault",
  prompt = "#tj381__manwang",
  interaction = function(self, player)
    local all_names = { "slash", "analeptic", "savage_assault" }
    local names = player:getViewAsCardNames(manwang.name, all_names)
    if player.phase ~= Player.Play or player:getMark(SA) > 0 then
      table.removeOne(names, "savage_assault")
    end
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).name == "es__poison" and
      table.contains(player:getCardIds("h"), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = manwang.name
    card:addSubcard(cards[1])
    return card
  end,
  before_use = function(self, player, use)
    if use.card.trueName == "slash" then
      use.extraUse = true
    elseif use.card.trueName == "savage_assault" then
      player.room:setPlayerMark(player, SA, 1)
    end
  end,
  enabled_at_play = function(self, player)
    return table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).name == "es__poison" end) ~= nil
  end,
  enabled_at_response = function(self, player, response)
    return table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).name == "es__poison" end) ~= nil
  end,
})

manwang:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card.trueName == "slash" and table.contains(card.skillNames, manwang.name)
  end,
})

-- ①你不会因【毒】失去体力
manwang:addEffect(fk.PreHpLost, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(manwang.name) and data.skillName == "poison"
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:preventHpLost()
  end,
})

-- ①【南蛮入侵】对你无效
manwang:addEffect(fk.PreCardEffect, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(manwang.name) and data.card.trueName == "savage_assault" and data.to == player
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data.nullified = true
  end,
})

-- ④当其他角色因你的【南蛮入侵】受到伤害后
manwang:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(manwang.name) and target ~= player and not target.dead and
      data.card and data.card.trueName == "savage_assault" then
      local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return e ~= nil and e.data.from == player
    end
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:printCard("es__poison", Card.Spade, 4)
    room:setCardMark(card, MarkEnum.DestructIntoDiscard, 1) -- 游戏外的牌：进入弃牌堆后销毁
    room:obtainCard(target, card, true, fk.ReasonJustMove, target, manwang.name)
  end,
})

-- AI：手里有【毒】时，在可选牌名（已按当前场合过滤）里推演【南蛮入侵】/【杀】/【酒】，取收益最高的。
manwang:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local skill = Fk.skills[manwang.name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not (spec and spec.choices) then return end
    local best, best_val = nil, 0
    for _, name in ipairs({ "savage_assault", "slash", "analeptic" }) do
      if table.contains(spec.choices, name) then
        ai.handler:update("Interaction", "1", "update", name)
        local poison = table.filter(ai:getEnabledCards(), function(id)
          return Fk:getCardById(id).name == "es__poison"
        end)
        if #poison > 0 then
          local id = poison[1]
          ai:selectCard(id, true)
          local card = ai:getSelectedCard()
          if card then
            if card.skill:getMinTargetNum(ai.player) == 0 then
              local tos = card:getDefaultTarget(ai.player) or {}
              if #tos > 0 then
                local v = ai:getBenefitOfEvents(function(logic)
                  logic:useCard { from = ai.player, tos = tos, card = card }
                end)
                if v > best_val then best, best_val = { { id }, {}, name }, v end
              end
            else
              for targets in self:searchTargetSelections(ai) do
                if #targets > 0 then
                  local v = ai:getBenefitOfEvents(function(logic)
                    logic:useCard { from = ai.player, tos = targets, card = card }
                  end)
                  if v > best_val then best, best_val = { { id }, targets, name }, v end
                end
              end
            end
          end
          ai:unSelectAllTargets()
          ai:selectCard(id, false)
        end
      end
    end
    return best, best_val
  end,
})

return manwang
