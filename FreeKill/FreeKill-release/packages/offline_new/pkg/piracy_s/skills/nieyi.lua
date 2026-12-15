
local nieyi = fk.CreateSkill {
  name = "ofl_evil__nieyi",
  derived_piles = "liufeng_ni",
}

Fk:loadTranslationTable{
  ["ofl_evil__nieyi"] = "孽裔",
  [":ofl_evil__nieyi"] = "回合开始时，你可以将至多两名角色的各一张牌置于你的武将牌上，称为“逆”；"..
  "你可以移去两张“逆”并视为使用一张【杀】。",

  ["#ofl_evil__nieyi"] = "孽裔：你可以移去两张“逆”，视为使用一张【杀】",
  ["#ofl_evil__nieyi-choose"] = "孽裔：你可以将至多两名角色各一张牌置为“逆”",
}

nieyi:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash",
  prompt = "#ofl_evil__nieyi",
  expand_pile = "liufeng_ni",
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = function (self, player, to_select, selected)
    return #selected < 2 and table.contains(player:getPile("liufeng_ni"), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 2 then return end
    local card = Fk:cloneCard("slash")
    card.skillName = nieyi.name
    card:addFakeSubcards(cards)
    return card
  end,
  before_use = function(self, player, use)
    player.room:moveCards({
      from = player,
      ids = use.card.fake_subcards,
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonPutIntoDiscardPile,
      skillName = nieyi.name,
    })
  end,
  enabled_at_play = function(self, player)
    return #player:getPile("liufeng_ni") >= 2
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getPile("liufeng_ni") >= 2
  end,
})

nieyi:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(nieyi.name) and
      table.find(player.room.alive_players, function (p)
        return not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return not p:isNude()
    end)
    local tos = room:askToChoosePlayers(player, {
      skill_name = nieyi.name,
      min_num = 1,
      max_num = 2,
      targets = targets,
      prompt = "#ofl_evil__nieyi-choose",
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if player.dead then return end
      if not p:isNude() and not p.dead then
        local id = room:askToChooseCard(player, {
          target = p,
          flag = "he",
          skill_name = nieyi.name,
        })
        player:addToPile("liufeng_ni", id, true, nieyi.name)
      end
    end
  end,
})

return nieyi
