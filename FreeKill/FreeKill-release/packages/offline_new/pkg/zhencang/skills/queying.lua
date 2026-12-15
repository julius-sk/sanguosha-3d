
local queying = fk.CreateSkill {
  name = "queying",
}

Fk:loadTranslationTable{
  ["queying"] = "雀影",
  [":queying"] = "若你的手牌数小于体力上限，你可以获得一张【影】以视为使用一张【杀】或【闪】。",

  ["#queying"] = "雀影：获得一张【影】，视为使用【杀】或【闪】",
}

local U = require "packages.utility.utility"

queying:addEffect("viewas", {
  pattern = "slash,jink",
  prompt = "#queying",
  interaction = function(self, player)
    local all_names = { "slash", "jink" }
    local names = player:getViewAsCardNames(queying.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    if #cards ~= 0 or self.interaction.data == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card.skillName = queying.name
    return card
  end,
  before_use = function (self, player, use)
    player.room:moveCardTo(U.getShade(player.room, 1), Card.PlayerHand, player, fk.ReasonJustMove, queying.name, nil, true, player)
  end,
  enabled_at_play = function (self, player)
    return player:getHandcardNum() < player.maxHp
  end,
  enabled_at_response = function (self, player, response)
    return not response and player:getHandcardNum() < player.maxHp
  end,
})

return queying
