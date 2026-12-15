
local zhaofud = fk.CreateSkill {
  name = "zhaofud",
}

Fk:loadTranslationTable{
  ["zhaofud"] = "照抚",
  [":zhaofud"] = "每回合限一次，你可以弃置所有手牌，视为使用：1.【杀】；2.【闪】；3.【桃】；4.【酒】。"..
  "若你恰好因此弃置序数张牌，可以令一名其他角色获得仅能转化对应牌名、且发动后或回合结束时失去的〖照抚〗。",

  ["#zhaofud"] = "照抚：弃置所有手牌，视为使用一张基本牌",
  ["#zhaofud-viewas"] = "照抚：弃置所有手牌，视为使用【%arg】",
  ["#zhaofud-choose"] = "照抚：你可以令一名其他角色获得仅能转化【%arg】的“照抚”",

  ["$zhaofud1"] = "吾儿若如春苗，吾当为春煦照之。",
  ["$zhaofud2"] = "母子连心，此情更应相印！",
  ["$zhaofud3"] = "数载养育之情，虽非己出，然更甚骨肉！",
  ["$zhaofud4"] = "子脩唤我为母，吾必终生以骨肉待之。",
}

local all_names = { "slash", "jink", "peach", "analeptic" }

zhaofud:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = "#zhaofud",
  filter_pattern = function (self, player, card_name, selected_cards)
    return {
      max_num = 0,
      min_num = 0,
      pattern = ".",
    }
  end,
  interaction_helper = function(self, player, selected_cards, selected_targets, extra_data)
    return UI.CardNameBox {
      choices = player:getViewAsCardNames(zhaofud.name, all_names),
      all_choices = all_names,
    }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if Fk.all_card_types[self.interaction.data] == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    cards = table.filter(player:getCardIds("h"), function (id)
      return not player:prohibitDiscard(id)
    end)
    card:addFakeSubcards(cards)
    card.skillName = zhaofud.name
    return card
  end,
  before_use = function (self, player, use)
    local room = player.room
    local n = #use.card.fake_subcards
    room:throwCard(use.card.fake_subcards, zhaofud.name, player, player)
    if n == table.indexOf(all_names, use.card.trueName) and
      not player.dead and #room:getOtherPlayers(player, false) > 0 then
      local to = player.room:askToChoosePlayers(player, {
        targets = room:getOtherPlayers(player, false),
        min_num = 1,
        max_num = 1,
        prompt = "#zhaofud-choose:::" .. use.card.trueName,
        skill_name = zhaofud.name,
        cancelable = true,
      })
      if #to > 0 then
        room:handleAddLoseSkills(to[1], use.card.trueName.."__zhaofud")
      end
    end
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(zhaofud.name, Player.HistoryTurn) == 0 and
      table.find(player:getCardIds("h"), function (id)
        return not player:prohibitDiscard(id)
      end)
  end,
  enabled_at_response = function (self, player, response)
    return not response and
      table.find(player:getCardIds("h"), function (id)
        return not player:prohibitDiscard(id)
      end)
  end,
})

return zhaofud
