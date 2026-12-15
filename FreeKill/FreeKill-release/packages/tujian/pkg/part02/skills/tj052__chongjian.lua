-- General: 文鸯 (tj052__wenyang) / Skill: 冲坚 (tj052__chongjian)
-- adapted from mobile/pkg/mobile_shiji/skills/chongjian.lua (FreeKill community package, GPL-3.0)
local tj052__chongjian = fk.CreateSkill {
  name = "tj052__chongjian",
  tags = { Skill.AttachedKingdom },
  attached_kingdom = {"wu"},
}

Fk:loadTranslationTable{
  ["tj052__chongjian"] = "冲坚",
  [":tj052__chongjian"] = "吴势力技，每回合每种花色限一次，你可以将一张装备牌当【酒】或无距离次数限制且无视防具的任意属性的【杀】使用，此【杀】造成伤害后，你获得受伤角色装备区里的X张牌（X为此次伤害的伤害值）。",

  ["#tj052__chongjian"] = "冲坚：将装备牌当【酒】，或无距离限制且无视防具的【杀】使用",

}

tj052__chongjian:addEffect("viewas", {
  prompt = "#tj052__chongjian",
  pattern = "slash,analeptic",
  interaction = function(self, player)
    local all_names = table.filter(Fk:getAllCardNames("b"), function (name)
      return Fk:cloneCard(name).trueName == "slash" or name == "analeptic"
    end)
    local names = player:getViewAsCardNames(tj052__chongjian.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    local card = Fk:getCardById(to_select)
    return #selected == 0 and card.type == Card.TypeEquip and
      not table.contains(player:getTableMark("tj052__chongjian-turn"), card.suit)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = tj052__chongjian.name
    return card
  end,
  before_use = function(self, player, use)
    -- once per suit per turn
    player.room:addTableMark(player, "tj052__chongjian-turn", use.card.suit)
    if use.card.trueName == "slash" then
      use.extraUse = true
      use.extra_data = use.extra_data or {}
      use.extra_data.tj052__chongjian = player
    end
  end,
  enabled_at_response = function(self, player, response)
    return not response
  end,
})
tj052__chongjian:addEffect(fk.Damage, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if not (player.dead or data.to.dead) and #data.to:getCardIds("e") > 0 then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      return use_event and (use_event.data.extra_data or {}).tj052__chongjian == player
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local num = math.min(#data.to:getCardIds("e"), data.damage)
    local cards = room:askToChooseCards(player, {
      target = data.to,
      min = num,
      max = num,
      flag = "e",
      skill_name = tj052__chongjian.name,
    })
    room:obtainCard(player, cards, true, fk.ReasonPrey, player, tj052__chongjian.name)
  end,
})
tj052__chongjian:addEffect(fk.TargetSpecified, {
  can_refresh = function (self, event, target, player, data)
    return (data.extra_data or {}).tj052__chongjian == player and not data.to.dead
  end,
  on_refresh = function (self, event, target, player, data)
    data.to:addQinggangTag(data)
  end,
})
tj052__chongjian:addEffect("targetmod", {
  bypass_distances = function(self, player, skill, card)
    return card and card.trueName == "slash" and table.contains(card.skillNames, tj052__chongjian.name)
  end,
  bypass_times = function(self, player, skill, scope, card)
    return card and card.trueName == "slash" and table.contains(card.skillNames, tj052__chongjian.name)
  end,
})

-- AI：出牌阶段把手里的装备牌（已装备的不用）当属性杀用，挑收益最高的目标；响应（濒死要酒等）走引擎默认。
tj052__chongjian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not spec then return nil end
    local names = table.filter(spec.choices or {}, function(n) return Fk:cloneCard(n).trueName == "slash" end)
    table.sort(names, function(a, b) return (a ~= "slash" and 0 or 1) < (b ~= "slash" and 0 or 1) end)
    local best, best_val = nil, 0
    for _, name in ipairs(names) do
      ai.handler:update("Interaction", "1", "update", name)
      local cards = table.filter(ai:getEnabledCards(), function(id)
        return table.contains(ai.player:getCardIds("h"), id)
      end)
      ai:sortCards(cards, "keep_value")
      local id = cards[1]
      if id then
        ai:selectCard(id, true)
        local card = ai:getSelectedCard()
        if card then
          for targets in self:searchTargetSelections(ai) do
            if #targets > 0 then
              local v = ai:getBenefitOfEvents(function(logic)
                logic:useCard { from = ai.player, tos = targets, card = card }
              end) - ai:getCardValue(id, "keep_value") / 10
              if v > best_val then best, best_val = { { id }, targets, name }, v end
            end
          end
        end
        ai:unSelectAllTargets()
        ai:selectCard(id, false)
      end
    end
    return best, best_val
  end,
})

return tj052__chongjian
