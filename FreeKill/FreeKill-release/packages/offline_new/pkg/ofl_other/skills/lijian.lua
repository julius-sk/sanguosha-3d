
local lijian = fk.CreateSkill {
  name = "ofl2__lijian",
}

Fk:loadTranslationTable{
  ["ofl2__lijian"] = "离间",
  [":ofl2__lijian"] = "自己回合里，可弃一张牌，然后指定两名男性角色进行【决斗】并决定出【杀】的先后。",

  ["#ofl2__lijian"] = "离间：弃置一张牌并选择两名男性角色，后选择的角色视为对先选择的角色使用【决斗】",
}

lijian:addEffect("active", {
  anim_type = "offensive",
  prompt = "#ofl2__lijian",
  card_num = 1,
  target_num = 2,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select)
  end,
  target_filter = function(self, player, to_select, selected)
    if #selected < 2 and to_select:isMale() then
      if #selected == 0 then
        return true
      else
        return to_select:canUseTo(Fk:cloneCard("duel"), selected[1])
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, lijian.name, player, player)
    if not effect.tos[1].dead then
      room:useVirtualCard("duel", {}, effect.tos[2], effect.tos[1], lijian.name)
    end
  end,
  target_tip = function(self, _, to_select, selected, _, _, selectable, _)
    if not selectable then return end
    if #selected == 0 or (#selected > 0 and selected[1] == to_select) then
      return "use_to"
    else
      return "use_from"
    end
  end,
})

return lijian
