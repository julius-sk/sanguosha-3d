local yingmen = fk.CreateSkill {
  name = "sxfy__yingmen",
  derived_piles = "sxfy__yingmen_fangke",
}

Fk:loadTranslationTable{
  ["sxfy__yingmen"] = "盈门",
  [":sxfy__yingmen"] = "出牌阶段限一次，若你没有“访客”，你可以摸两张牌，然后你可以将等量的基本牌或普通锦囊牌置于你的武将牌上，称为“访客”。",

  ["sxfy__yingmen_fangke"] = "访客",
  ["#sxfy__yingmen"] = "盈门：你可以摸两张牌，然后可以将等量基本牌或普通锦囊牌置为“访客”",
  ["#sxfy__yingmen-put"] = "盈门：你可以将两张基本牌或普通锦囊牌置为“访客”",
}

yingmen:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#sxfy__yingmen",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(yingmen.name, Player.HistoryPhase) == 0 and
      #player:getPile("sxfy__yingmen_fangke") == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = yingmen.name
    local player = effect.from
    player:drawCards(2, skillName)

    local cards = table.filter(player:getCardIds("he"), function(id)
      local card = Fk:getCardById(id, true)
      return card.type == Card.TypeBasic or card:isCommonTrick()
    end)
    cards = room:askToCards(player, {
      min_num = 2,
      max_num = 2,
      include_equip = true,
      skill_name = skillName,
      pattern = tostring( Exppattern{ id = cards } ),
      prompt = "#sxfy__yingmen-put",
      cancelable = true,
    })
    if #cards > 0 then
      player:addToPile("sxfy__yingmen_fangke", cards, true, skillName, player)
    end
  end,
})

return yingmen
