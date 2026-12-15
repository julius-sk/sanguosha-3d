local wzzz__fankui_active = fk.CreateSkill {
  name = "#wzzz__fankui_active",
}

Fk:loadTranslationTable{
  ["#wzzz__fankui_active"] = "反馈",
  ["wzzz__fankui_prey"] = "获得一名角色区域里一张牌",
  ["wzzz__fankui_hand"] = "观看一名角色手牌并获得其中一张牌",
}

wzzz__fankui_active:addEffect("active", {
  interaction = function (self, player)
    local choices = { "wzzz__fankui_prey" }
    if Fk.skill_skels["wzzz__fankui"]:withinBranchTimesLimit(player, "hand", Player.HistoryRound) then
      table.insert(choices, "wzzz__fankui_hand")
    end
    return UI.ComboBox { choices = choices }
  end,
  card_num = 0,
  target_num = 1,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if #selected == 0 then
      if self.interaction.data == "wzzz__fankui_hand" then
        return to_select ~= player and not to_select:isKongcheng()
      else
        if to_select == player then
          return #player:getCardIds("ej") > 0
        else
          return not to_select:isNude()
        end
      end
    end
  end,
})

return wzzz__fankui_active
