
local rende = fk.CreateSkill{
  name = "wzzz__rende",
}

Fk:loadTranslationTable{
  ["wzzz__rende"] = "仁德",
  [":wzzz__rende"] = "出牌阶段每名角色限一次，你可以将任意张手牌交给一名其他角色，当你于此阶段给出第二张牌时，你可以选择一项："..
  "1.视为使用一张基本牌；2.回复1点体力并于此阶段取消此技能“每名角色限一次”的限制。",

  ["#wzzz__rende"] = "仁德：将任意张手牌交给一名角色，若此阶段交出达到两张，你可以视为选择一项",
  ["wzzz__rende_basic"] = "视为使用一张基本牌",
  ["wzzz__rende_recover"] = "回复1点体力，此阶段“仁德”取消目标限制",
  ["#wzzz__rende-use"] = "仁德：你可以视为使用一张基本牌",

  ["$wzzz__rende1"] = "仁爱之心，贤德之才。",
  ["$wzzz__rende2"] = "以德服人，以仁待人。",
}

rende:addEffect("active", {
  anim_type = "support",
  min_card_num = 1,
  target_num = 1,
  prompt = "#wzzz__rende",
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and
      (player:getMark("wzzz__rende_update-phase") > 0 or not table.contains(player:getTableMark("wzzz__rende-phase"), to_select))
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local cards = effect.cards
    room:addTableMark(player, "wzzz__rende-phase", target)
    local n = player:getMark("wzzz__rende_num-phase")
    room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, rende.name, nil, false, player)
    room:addPlayerMark(player, "wzzz__rende_num-phase", #cards)
    if n < 2 and n + #cards >= 2 then
      local choice = room:askToChoice(player, {
        choices = { "wzzz__rende_basic", "wzzz__rende_recover", "Cancel" },
        skill_name = rende.name,
      })
      if choice == "wzzz__rende_basic" then
        cards = room:getUniversalCards("b")
        local use = room:askToUseRealCard(player, {
          pattern = cards,
          skill_name = rende.name,
          prompt = "#wzzz__rende-use",
          extra_data = {
            bypass_times = false,
            extraUse = false,
            expand_pile = cards,
          },
          cancelable = true,
          skip = true,
        })
        if use then
          local card = Fk:cloneCard(use.card.name)
          card.skillName = rende.name
          room:useCard{
            from = player,
            tos = use.tos,
            card = card,
          }
        end
      elseif choice == "wzzz__rende_recover" then
        room:setPlayerMark(player, "wzzz__rende_update-phase", 1)
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = rende.name,
        }
      end
    end
  end,
})

return rende
