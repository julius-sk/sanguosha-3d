-- General: 星曹仁 (tj012__xingcaoren)
-- Skill: 砺锋 (tj012__lifeng)
-- adapted from tenyear/pkg/tenyear_star/skills/lifeng.lua (GPL-3.0)
local lifeng = fk.CreateSkill {
  name = "tj012__lifeng",
}

Fk:loadTranslationTable{
  ["tj012__lifeng"] = "砺锋",
  [":tj012__lifeng"] = "你可以将一张本回合未被所有角色使用过的颜色的手牌当【无懈可击】或不计入次数的【杀】使用。",

  ["#tj012__lifeng"] = "砺锋：将一张牌当不计次数的【杀】或【无懈可击】使用",
}

lifeng:addEffect("viewas", {
  pattern = "slash,nullification",
  prompt = "#tj012__lifeng",
  interaction = function(self, player)
    local all_names = {"slash", "nullification"}
    local names = player:getViewAsCardNames(lifeng.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox {choices = names, all_choices = all_names}
  end,
  handly_pile = true,
  filter_pattern = function (self, player, card_name)
    local colors = { "red", "black", "nocolor" }
    for _, c in ipairs(player:getTableMark("tj012__lifeng-turn")) do
      table.removeOne(colors, c)
    end
    if #colors > 0 then
      return {
        max_num = 1,
        min_num = 1,
        pattern = ".|.|" .. table.concat(colors, ",") .. "|^equip",
      }
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or self.interaction.data == nil then return end
    local card_name = self.interaction.data
    local card = Fk:cloneCard(card_name)
    card.skillName = lifeng.name
    card:addSubcard(cards[1])
    return card
  end,
  before_use = function (self, player, use)
    use.extraUse = true
  end,
  enabled_at_play = function(self, player)
    return #player:getTableMark("tj012__lifeng-turn") < 3
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getTableMark("tj012__lifeng-turn") < 3
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getTableMark("tj012__lifeng-turn") < 3 and #player:getHandlyIds() > 0
  end,
})

lifeng:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, lifeng.name)
  end,
})

lifeng:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(lifeng.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "tj012__lifeng-turn", data.card:getColorString())
  end,
})

lifeng:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    local mark = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      table.insertIfNeed(mark, e.data.card:getColorString())
    end, Player.HistoryTurn)
    if #mark > 0 then
      room:setPlayerMark(player, "tj012__lifeng-turn", mark)
    end
  end
end)

-- AI：出牌阶段只考虑当【杀】用（先设弹窗值，再选牌、遍历目标）；无懈询问只用真牌，不走这里
lifeng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not (spec and table.contains(spec.choices or {}, "slash")) then return end
    ai.handler:update("Interaction", "1", "update", "slash")
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local best_ret, best_val = nil, 0
    for i = 1, math.min(2, #cards) do
      local id = cards[i]
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = ai.player, tos = targets, card = card }
            end) - ai:getCardValue(id, "keep_value") / 10
            if v > best_val then best_ret, best_val = { { id }, targets, "slash" }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(id, false)
    end
    return best_ret, best_val
  end,
})

return lifeng
