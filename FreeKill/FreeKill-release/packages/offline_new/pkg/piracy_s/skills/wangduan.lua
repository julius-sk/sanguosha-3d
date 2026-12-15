
local wangduan = fk.CreateSkill {
  name = "ofl_evil__wangduan",
}

Fk:loadTranslationTable{
  ["ofl_evil__wangduan"] = "妄断",
  [":ofl_evil__wangduan"] = "出牌阶段限一次，你可以选择一名角色，攻击范围包含其的角色依次选择一项：1.弃置一张武器牌；2.令其摸一张牌。",

  ["#ofl_evil__wangduan"] = "妄断：指定一名角色，攻击范围内含有其的角色选择弃一张武器牌或令目标摸一张牌",
  ["ofl_evil__wangduan_target"] = "妄断目标",
  ["ofl_evil__wangduan_tos"] = "被妄断",
  ["#ofl_evil__wangduan-discard"] = "妄断：弃置一张武器牌，否则 %dest 摸一张牌",
}

wangduan:addEffect("active", {
  anim_type = "support",
  prompt = "#ofl_evil__wangduan",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(wangduan.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  target_tip = function (self, player, to_select, selected, selected_cards, card, selectable, extra_data)
    if #selected == 0 then return end
    if to_select == selected[1] then
      return "ofl_evil__wangduan_target"
    else
      if to_select:inMyAttackRange(selected[1]) then
        return { { content = "ofl_evil__wangduan_tos", type = "warning" } }
      end
    end
  end,
  on_use = function(self, room, effect)
    local target = effect.tos[1]
    for _, p in ipairs(room:getOtherPlayers(target)) do
    if p:inMyAttackRange(target) and not p.dead then
      if #room:askToDiscard(p, {
        skill_name = wangduan.name,
        min_num = 1,
        max_num = 1,
        include_equip = true,
        cancelable = not target.dead,
        pattern = ".|.|.|.|.|weapon",
        prompt = "#ofl_evil__wangduan-discard::"..target.id
        }) == 0 then
          if not target.dead then
            target:drawCards(1, wangduan.name)
          end
        end
      end
    end
  end,
})

return wangduan