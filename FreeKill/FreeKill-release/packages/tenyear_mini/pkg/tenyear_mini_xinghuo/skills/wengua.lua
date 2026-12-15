
local wengua = fk.CreateSkill {
  name = "ty_m__wengua",
  attached_skill_name = "ty_m__wengua&",
}

Fk:loadTranslationTable{
  ["ty_m__wengua"] = "问卦",
  [":ty_m__wengua"] = "所有角色的出牌阶段限一次，其可以交给你一张牌，你可以将此牌置于牌堆顶或牌堆底，然后你与其从另一端摸一张牌"..
  "（若是你自己的回合则改为摸两张牌）。",

  ["#ty_m__wengua"] = "问卦：你可以将一张牌置于牌堆顶或牌堆底，摸两张牌",

  ["$ty_m__wengua1"] = "阴阳相生相克，万事周而复始。",
  ["$ty_m__wengua2"] = "卦不能佳，可须异日。",
}

wengua:addEffect("active", {
  anim_type = "support",
  prompt = "#ty_m__wengua",
  card_num = 1,
  target_num = 0,
  interaction = UI.OptionBox { options = { "Top", "Bottom" }, direct_send = true },
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_cards == 1 then
      return { "Top", "Bottom" }
    end
    return {}
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(wengua.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local index = 1
    local fromPlace = "bottom"
    if self.interaction.data == "Bottom" then
      index = -1
      fromPlace = "top"
    end
    room:moveCards({
      ids = effect.cards,
      from = player,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonPut,
      skillName = wengua.name,
      drawPilePosition = index,
    })
    if not player.dead then
      player:drawCards(2, wengua.name, fromPlace)
    end
  end,
})

return wengua
