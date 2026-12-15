local lingyue = fk.CreateSkill {
  name = "mrss__lingyue",
}

Fk:loadTranslationTable{
  ["mrss__lingyue"] = "灵跃",
  [":mrss__lingyue"] = "每回合限一次，你可以消耗1点能量并使用/收回一张装备牌，视为使用一张无次数限制的基本牌/普通锦囊牌。",

  ["#mrss__lingyue1"] = "灵跃：消耗1点能量，使用一张装备牌，视为使用一张无次数限制的基本牌",
  ["#mrss__lingyue2"] = "灵跃：消耗1点能量，收回一张装备，视为使用一张普通锦囊牌",
}

local U = require "packages.offline_new.ofl_util"

lingyue:addEffect("viewas", {
  pattern = ".",
  prompt = function (self, player)
    if self.interaction.data == nil then
      return ""
    elseif Fk:cloneCard(self.interaction.data).type == Card.TypeBasic then
      return "#mrss__lingyue1"
    elseif Fk:cloneCard(self.interaction.data).type == Card.TypeTrick then
      return "#mrss__lingyue2"
    end
  end,
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    local names = player:getViewAsCardNames(lingyue.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 and self.interaction.data then
      if Fk:cloneCard(self.interaction.data).type == Card.TypeBasic then
        if table.contains(player:getHandlyIds(), to_select) then
          local card = Fk:getCardById(to_select)
          return card.type == Card.TypeEquip and player:canUseTo(card, player)
        end
      elseif Fk:cloneCard(self.interaction.data).type == Card.TypeTrick then
        return table.contains(player:getCardIds("e"), to_select)
      end
    end
  end,
  view_as = function(self, player, cards)
    if not self.interaction.data or #cards == 0 then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addFakeSubcards(cards)
    card.skillName = lingyue.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    use.extraUse = true
    U.costEnergy(player, 1, "mrss")
    local id = use.card.fake_subcards[1]
    if use.card.type == Card.TypeBasic then
      room:useCard{
        from = player,
        tos = { player },
        card = Fk:getCardById(id),
      }
    elseif use.card.type == Card.TypeTrick then
      room:obtainCard(player, id, true, fk.ReasonJustMove, player, lingyue.name)
    end
  end,
  enabled_at_play = function(self, player)
    if player:usedSkillTimes(lingyue.name, Player.HistoryTurn) == 0 and player:getMark("@!mrss_energy") > 0 then
      if #player:getViewAsCardNames(lingyue.name, Fk:getAllCardNames("b")) > 0 and #player:getHandlyIds() > 0 then
        return true
      end
      if #player:getViewAsCardNames(lingyue.name, Fk:getAllCardNames("t")) > 0 and #player:getCardIds("e") > 0 then
        return true
      end
    end
  end,
  enabled_at_response = function(self, player, response)
    if response then return end
    if player:usedSkillTimes(lingyue.name, Player.HistoryTurn) == 0 and player:getMark("@!mrss_energy") > 0 then
      if #player:getViewAsCardNames(lingyue.name, Fk:getAllCardNames("b")) > 0 and #player:getHandlyIds() > 0 then
        return true
      end
      if #player:getViewAsCardNames(lingyue.name, Fk:getAllCardNames("t")) > 0 and #player:getCardIds("e") > 0 then
        return true
      end
    end
  end,
  enabled_at_nullification = function (self, player, data)
    return player:usedSkillTimes(lingyue.name, Player.HistoryTurn) == 0 and
      player:getMark("@!mrss_energy") > 0 and #player:getCardIds("e") > 0
  end,
})

lingyue:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return card and table.contains(card.skillNames, lingyue.name)
  end,
})

return lingyue
