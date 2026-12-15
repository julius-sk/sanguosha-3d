
local yaoming = fk.CreateSkill{
  name = "wzzz__yaoming",
  max_branches_use_time = {
    ["discard"] = {
      [Player.HistoryPhase] = 1
    },
    ["draw"] = {
      [Player.HistoryPhase] = 1
    },
  },
}

Fk:loadTranslationTable{
  ["wzzz__yaoming"] = "邀名",
  [":wzzz__yaoming"] = "出牌阶段各限一次，或当你受到1点伤害后，你可以选择一项："..
  "1.弃置一名手牌数不小于你的其他角色的一张牌；2.令一名手牌数不大于你的其他角色摸一张牌。",

  ["#wzzz__yaoming"] = "邀名：弃置一名角色一张牌或令其摸一张牌",
  ["wzzz__yaoming_throw"] = "弃置其一张牌",
  ["wzzz__yaoming_draw"] = "令其摸一张牌",

  ["$wzzz__yaoming1"] = "山不让纤介，而成其危；海不辞丰盈，而成其邃。",
  ["$wzzz__yaoming2"] = "取上方可得中，取下则无所得矣。",
}

yaoming:addEffect("active", {
  anim_type = "control",
  card_num = 0,
  target_num = 1,
  prompt = "#wzzz__yaoming",
  interaction = function (self, player)
    local choices = { "wzzz__yaoming_draw", "wzzz__yaoming_throw" }
    if player.phase == Player.Play and not yaoming:withinBranchTimesLimit(player, "discard", Player.HistoryPhase) then
      table.remove(choices, 2)
    end
    if player.phase == Player.Play and not yaoming:withinBranchTimesLimit(player, "draw", Player.HistoryPhase) then
      table.remove(choices, 1)
    end
    return UI.ComboBox { choices = choices }
  end,
  can_use = function(self, player)
    return yaoming:withinBranchTimesLimit(player, "discard", Player.HistoryPhase) or
      yaoming:withinBranchTimesLimit(player, "draw", Player.HistoryPhase)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 and to_select ~= player then
      if self.interaction.data == "wzzz__yaoming_throw" then
        return not to_select:isNude() and to_select:getHandcardNum() >= player:getHandcardNum()
      else
        return to_select:getHandcardNum() <= player:getHandcardNum()
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local choice = self.interaction.data
    if choice == "wzzz__yaoming_throw" then
      if player.phase == Player.Play then
        player:addSkillBranchUseHistory(yaoming.name, "discard", 1)
      end
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "he",
        skill_name = yaoming.name,
      })
      room:throwCard(id, yaoming.name, target, player)
    else
      player:addSkillBranchUseHistory(yaoming.name, "draw", 1)
      target:drawCards(1, yaoming.name)
    end
  end,
})

yaoming:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function (self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(yaoming.name)
  end,
  on_cost = function (self, event, target, player, data)
    local success, dat = player.room:askToUseActiveSkill(player, {
      skill_name = yaoming.name,
      prompt = "#wzzz__yaoming",
      cancelable = true,
      skip = true,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local skill = Fk.skills[yaoming.name]
    skill:onUse(player.room, {
      from = player,
      tos = event:getCostData(self).tos,
    })
  end,
})

return yaoming
