
local jieyil = fk.CreateSkill{
  name = "jieyil",
}

Fk:loadTranslationTable{
  ["jieyil"] = "结义",
  [":jieyil"] = "出牌阶段，你可以交给一名其他角色两张手牌，然后视为使用一张无次数限制的基本牌。",

  ["#jieyil"] = "结义：交给一名其他角色两张手牌，然后视为使用一张基本牌",
  ["#jieyil-ask"] = "结义：视为使用一张基本牌",

  ["$jieyil1"] = "备，愿结交天下豪杰。",
  ["$jieyil2"] = "仁之所至，何吝外物。",
}

jieyil:addEffect("active", {
  anim_type = "support",
  card_num = 2,
  target_num = 1,
  prompt = "#jieyil",
  card_filter = function(self, player, to_select, selected)
    return #selected < 2 and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:moveCardTo(effect.cards, Player.Hand, target, fk.ReasonGive, jieyil.name, nil, false, player)
    if player.dead then return end
    local cards = room:getUniversalCards("b")
    local use = room:askToUseRealCard(player, {
      pattern = cards,
      skill_name = jieyil.name,
      prompt = "#jieyil-ask",
      extra_data = {
        bypass_times = true,
        extraUse = true,
        expand_pile = cards,
      },
      cancelable = true,
      skip = true,
    })
    if use then
      local card = Fk:cloneCard(use.card.name)
      card.skillName = jieyil.name
      room:useCard{
        from = player,
        tos = use.tos,
        card = card,
      }
    end
  end,
})

return jieyil
