
local youyu = fk.CreateSkill {
  name = "ofl__youyu",
  max_branches_use_time = {
    ["turnover"] = {
      [Player.HistoryPhase] = 1,
    },
    ["discard"] = {
      [Player.HistoryPhase] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["ofl__youyu"] = "诱瑜",
  [":ofl__youyu"] = "出牌阶段各限一次，你可以失去1点体力，令一名角色选择一项：1.翻面，摸两张牌；2.弃两张牌，使用一张【杀】。",

  ["#ofl__youyu"] = "诱瑜：失去1点体力，令一名角色选择一项",
  ["#ofl__youyu-discard"] = "诱瑜：请弃置两张牌；或点“取消”，翻面并摸两张牌",
  ["#ofl__youyu-slash"] = "诱瑜：你可以使用一张【杀】",
}

youyu:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl__youyu",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player.hp > 0 and
      (youyu:withinBranchTimesLimit(player, "turnover", Player.HistoryPhase) or
      youyu:withinBranchTimesLimit(player, "discard", Player.HistoryPhase))
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:loseHp(player, 1, youyu.name, player)
    if target.dead then return end
    if not youyu:withinBranchTimesLimit(player, "discard", Player.HistoryPhase) then
      player:addSkillBranchUseHistory(youyu.name, "turnover", 1)
      target:turnOver()
      if not target.dead then
        target:drawCards(2, youyu.name)
      end
      return
    elseif not youyu:withinBranchTimesLimit(player, "turnover", Player.HistoryPhase) then
      player:addSkillBranchUseHistory(youyu.name, "discard", 1)
      room:askToDiscard(target, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = youyu.name,
        prompt = "#ofl__youyu-discard",
        cancelable = false,
      })
      if not target.dead then
        local use = room:askToUseCard(target, {
          pattern = "slash",
          skill_name = youyu.name,
          prompt = "#ofl__youyu-slash",
          extra_data = {
            bypass_times = true,
          }
        })
        if use then
          use.extraUse = true
          room:useCard(use)
        end
      end
      return
    end
    if #room:askToDiscard(target, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = youyu.name,
        prompt = "#ofl__youyu-discard",
        cancelable = true,
      }) == 2 then
      player:addSkillBranchUseHistory(youyu.name, "discard", 1)
      if not target.dead then
        local use = room:askToUseCard(target, {
          pattern = "slash",
          skill_name = youyu.name,
          prompt = "#ofl__youyu-slash",
          extra_data = {
            bypass_times = true,
          }
        })
        if use then
          use.extraUse = true
          room:useCard(use)
        end
      end
    else
      player:addSkillBranchUseHistory(youyu.name, "turnover", 1)
      target:turnOver()
      if not target.dead then
        target:drawCards(2, youyu.name)
      end
    end
  end,
})

return youyu
