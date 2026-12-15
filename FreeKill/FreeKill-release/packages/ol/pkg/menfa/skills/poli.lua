
local poli = fk.CreateSkill {
  name = "poli",
  tags = { Skill.Family },
}

Fk:loadTranslationTable{
  ["poli"] = "破立",
  [":poli"] = "宗族技，出牌阶段限一次，若你的手牌均置灰，你可以将一名同族角色的一张牌置于牌堆顶，然后获得一张不同类别的牌。",

  ["#poli"] = "破立：将一名同族角色的一张牌置于牌堆顶，然后获得一张不同类别的牌",
}

local U = require "packages.utility.utility"

poli:addEffect("active", {
  anim_type = "control",
  prompt = "#poli",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(poli.name, Player.HistoryPhase) == 0 and
      not table.find(player:getCardIds("h"), function(id)
        local card = Fk:getCardById(id)
        return (player:canUse(card) and not player:prohibitUse(card)) or #(card.special_skills or {}) > 0
      end)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and not to_select:isNude() and U.FamilyMember(player, to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local id = room:askToChooseCard(player, {
      target = target,
      flag = "he",
      skill_name = poli.name,
    })
    local type = Fk:getCardById(id):getTypeString()
    room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonJustMove, poli.name, nil, false, player)
    if not player.dead then
      local card = room:getCardsFromPileByRule(".|.|.|.|.|^"..type)
      if #card > 0 then
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, poli.name, nil, false, player)
      end
    end
  end,
})

return poli
