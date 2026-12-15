
local pozhen = fk.CreateSkill{
  name = "ol__pozhen",
  related_skills = { "ol__jingmou" },
  max_branches_use_time = {
    ["slash"] = {
      [Player.HistoryTurn] = 1
    },
    ["duel"] = {
      [Player.HistoryTurn] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["ol__pozhen"] = "破阵",
  [":ol__pozhen"] = "每回合各限一次，你可以将至少半数手牌（向下取整），当无次数的【杀】或【决斗】使用，然后因此受到伤害的角色本回合不能使用手牌。"..
  "当你首次因此【决斗】受到伤害时，防止之，然后你失去此技能，变更势力至魏，获得〖靖谋〗。",

  ["#ol__pozhen"] = "破阵：将至少%arg张牌当【杀】或【决斗】使用",
  ["@@ol__pozhen-turn"] = "禁用手牌",

  ["$ol__pozhen1"] = "",
  ["$ol__pozhen2"] = "",
}

pozhen:addEffect("viewas", {
  pattern = "slash,duel",
  anim_type = "offensive",
  prompt = function(self, player)
    return "#ol__pozhen:::"..(player:getHandcardNum() // 2)
  end,
  filter_pattern = function(self, player, card_name)
    return {
      min_num = player:getHandcardNum() // 2,
      max_num = math.huge,
      pattern = ".|.|.|hand",
    }
  end,
  interaction_helper = function(self, player, selected_cards)
    local all_names = { "slash", "duel" }
    local names = table.filter(all_names, function(name)
      return pozhen:withinBranchTimesLimit(player, name, Player.HistoryTurn)
    end)
    if #names == 0 then return end
    names = player:getViewAsCardNames(pozhen.name, names, selected_cards)
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  view_as = function(self, player, cards)
    if self.interaction.data == nil or #cards < math.max((player:getHandcardNum() // 2), 1) then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, pozhen.name, cards)
  end,
  history_branch = function(self, player, data)
    return data.interaction_data
  end,
  before_use = function(self, player, use)
    use.extraUse = true
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
}, { check_skill_limit = true })

pozhen:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pozhen.name) and
      data.card and table.contains(data.card.skillNames, pozhen.name) and data.card.name == "duel" and
      player:usedEffectTimes(self.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    room:changeKingdom(player, "wei", true)
    room:handleAddLoseSkills(player, "-ol__pozhen|ol__jingmou")
  end,
})

pozhen:addEffect(fk.Damaged, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not player.dead and
      data.card and table.contains(data.card.skillNames, pozhen.name)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@ol__pozhen-turn", 1)
  end,
})

pozhen:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and table.contains(card.skillNames, pozhen.name)
  end,
})

pozhen:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:getMark("@@ol__pozhen-turn") > 0 and card then
      return table.find(Card:getIdList(card), function (id)
        return table.contains(player:getCardIds("h"), id)
      end)
    end
  end,
})

return pozhen
