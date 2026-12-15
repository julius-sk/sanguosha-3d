
local shengshou = fk.CreateSkill{
  name = "ofl__shengshou",
}

Fk:loadTranslationTable{
  ["ofl__shengshou"] = "圣授",
  [":ofl__shengshou"] = "你的回合限X次，你可以令一名角色视为使用一张非伤害牌（X为你的“神格”数）。",

  ["#ofl__shengshou"] = "圣授：令一名角色视为使用一张非伤害牌",
  ["#ofl__shengshou-use"] = "圣授：请视为使用一张非伤害牌",
}

shengshou:addEffect("active", {
  anim_type = "support",
  prompt = "#ofl__shengshou",
  card_num = 0,
  target_num = 1,
  times = function (self, player)
    return Fk:currentRoom():getCurrent() == player and
      player:getMark("@ofl__shenge") - player:usedSkillTimes(shengshou.name, Player.HistoryTurn) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(shengshou.name, Player.HistoryTurn) < player:getMark("@ofl__shenge")
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local target = effect.tos[1]
    local names = table.filter(Fk:getAllCardNames("bt"), function (name)
      return not Fk:cloneCard(name).is_damage_card
    end)
    room:askToUseVirtualCard(target, {
      name = names,
      skill_name = shengshou.name,
      prompt = "#ofl__shengshou-use",
      cancelable = false,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
    })
  end,
})

return shengshou
