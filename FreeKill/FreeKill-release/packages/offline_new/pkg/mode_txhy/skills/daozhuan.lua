
local daozhuan = fk.CreateSkill {
  name = "ofl_shi__daozhuan",
}

Fk:loadTranslationTable{
  ["ofl_shi__daozhuan"] = "道转",
  [":ofl_shi__daozhuan"] = "每回合限一次，当你需使用基本牌时，你可以将你或当前回合角色的一张牌置入弃牌堆，视为使用此牌。",

  ["$ofl_shi__daozhuan1"] = "吾承天道法，闭其凶恶之路，开天太平之阶。",
  ["$ofl_shi__daozhuan2"] = "幸欲报天地之功而得寿者，努力信道勿懈。",
  ["$ofl_shi__daozhuan3"] = "不学无求贤，不耕无求收，子知之乎？",
  ["$ofl_shi__daozhuan4"] = "哀哉！有志之士，早计早计，无负今言。",
}

daozhuan:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = function (self, player, selected_cards, selected)
    if Fk:currentRoom().current == player then
      return "#daozhuan_self"
    else
      return "#daozhuan::"..Fk:currentRoom().current.id
    end
  end,
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(daozhuan.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_names = all_names }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = daozhuan.name
    return card
  end,
  before_use = function (self, player, use)
    local room = player.room
    local card_data, extra_data, visible_data = {}, { prohibit = {} }, {}
    if room.current ~= player then
      if not room.current:isKongcheng() then
        table.insert(card_data, { room.current.general, room.current:getCardIds("h") })
        for _, id in ipairs(room.current:getCardIds("h")) do
          if not player:cardVisible(id) then
            visible_data[tostring(id)] = false
          end
        end
        if next(visible_data) == nil then visible_data = nil end
        extra_data.visible_data = visible_data
      end
      if #room.current:getCardIds("e") > 0 then
        table.insert(card_data, { Fk:translate(room.current.general).." ", room.current:getCardIds("e") })
      end
    end
    if not player:isKongcheng() then
      table.insert(card_data, { player.general, player:getCardIds("h") })
      local cards = table.filter(player:getCardIds("h"), function(id)
        return player:prohibitDiscard(id)
      end)
      extra_data.prohibit = cards
    end
    if #player:getCardIds("e") > 0 then
      table.insert(card_data, { Fk:translate(player.general).." ", player:getCardIds("e") })
    end
    local result = room:askToPoxi(player, {
      poxi_type = "daozhuan",
      data = card_data,
      cancelable = false,
      extra_data = extra_data,
    })
    room:moveCardTo(result, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, daozhuan.name, nil, true, player)
  end,
  enabled_at_play = function(self, player)
    return player:usedSkillTimes(daozhuan.name) == 0 and not (player:isNude() and Fk:currentRoom().current:isNude())
  end,
  enabled_at_response = function(self, player, response)
    return not response and
      player:usedSkillTimes(daozhuan.name) == 0 and
      not (player:isNude() and Fk:currentRoom().current:isNude()) and
      #player:getViewAsCardNames(daozhuan.name, Fk:getAllCardNames("b")) > 0
  end,
})

return daozhuan
