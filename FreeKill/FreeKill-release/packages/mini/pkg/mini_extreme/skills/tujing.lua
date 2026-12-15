
local tujing = fk.CreateSkill {
  name = "mini__tujing",
}

Fk:loadTranslationTable{
  ["mini__tujing"] = "图荆",
  [":mini__tujing"] = "出牌阶段每名角色限一次，你可以选择一名角色并弃置一种花色的所有手牌，视为对其使用一张你本回合使用过的普通锦囊牌，"..
  "若目标手牌中没有与你弃置牌花色相同的牌，此牌对其额外结算一次。",

  ["#mini__tujing"] = "图荆：选择一名角色并弃置一种花色的手牌，视为对其使用一张普通锦囊牌",
  ["#mini__tujing-use"] = "图荆：视为对 %dest 使用一张普通锦囊牌",

  ["$mini__tujing1"] = "",
  ["$mini__tujing2"] = "",
}

local U = require "packages.utility.utility"

tujing:addEffect("active", {
  anim_type = "control",
  prompt = "#mini__tujing",
  card_num = 0,
  target_num = 1,
  interaction = function (self, player)
    local choices = {}
    for _, id in ipairs(player:getCardIds("h")) do
      if not player:prohibitDiscard(id) then
        table.insertIfNeed(choices, Fk:getCardById(id):getSuitString(true))
      end
    end
    table.removeOne(choices, "log_nosuit")
    return UI.ComboBox { choices = choices }
  end,
  can_use = function(self, player)
    return not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards, card, extra_data)
    return #selected == 0 and not table.contains(player:getTableMark("mini__tujing-phase"), to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:addTableMark(player, "mini__tujing-phase", target)
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getSuitString(true) == self.interaction.data
    end)
    if #cards == 0 then return end
    room:throwCard(cards, tujing.name, player, player)
    if player.dead or target.dead then return end
    local names = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      local use = e.data
      if use.from == player and use.card:isCommonTrick() then
        local card = Fk:cloneCard(use.card.name)
        card.skillName = tujing.name
        if not player:isProhibited(target, card) then
          table.insertIfNeed(names, use.card.name)
        end
      end
    end, Player.HistoryTurn)
    if #names == 0 then return end
    local choice = U.askForChooseCardNames(room, player, names, 1, 1, tujing.name, "#mini__tujing-use::"..target.id, names, false)[1]
    local card = Fk:cloneCard(choice)
    card.skillName = tujing.name
    local use = {
      from = player,
      tos = { target },
      card = card,
    }
    if not table.find(target:getCardIds("h"), function (id)
      return Fk:getCardById(id):getSuitString(true) == self.interaction.data
    end) then
      use.additionalEffectToPlayer = {}
      use.additionalEffectToPlayer[target] = 1
    end
    room:useCard(use)
  end,
})

return tujing
