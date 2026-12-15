
local fankui = fk.CreateSkill {
  name = "wzzz__fankui",
  max_branches_use_time = {
    ["hand"] = {
      [Player.HistoryRound] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["wzzz__fankui"] = "反馈",
  [":wzzz__fankui"] = "当你受到1点伤害后，你可以选择一项：1.你获得一名角色区域里的一张牌；2.观看一名角色手牌并获得其中一张牌（每轮限一次）。",

  ["#wzzz__fankui-choose"] = "反馈：选择一名角色并选择一项",
  ["#wzzz__fankui-prey"] = "反馈：获得 %dest 一张牌",

  ["$wzzz__fankui1"] = "尔等自作聪明，咎由自取！",
  ["$wzzz__fankui2"] = "了解敌人，比了解自己更重要。",
}

fankui:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fankui.name) and
      table.find(player.room.alive_players, function (p)
        return p == player and #player:getCardIds("ej") > 0 or not p:isNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#wzzz__fankui_active",
      prompt = "#wzzz__fankui-choose",
      cancelable = true,
    })
    if success and dat then
      event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    local card
    if choice == "wzzz__fankui_hand" then
      player:addSkillBranchUseHistory(fankui.name, "hand", 1)
      card = room:askToChooseCards(player, {
        target = to,
        min = 1,
        max = 1,
        flag = { card_data = { { to.general, to:getCardIds("h") } } },
        skill_name = fankui.name,
        prompt = "#wzzz__fankui-prey::"..to.id,
      })
    else
      card = room:askToChooseCard(player, {
        target = to,
        flag = to == player and "ej" or "hej",
        skill_name = fankui.name,
        prompt = "#wzzz__fankui-prey::"..to.id,
      })
    end
    room:obtainCard(player, card, false, fk.ReasonPrey, player, fankui.name)
  end,
})

return fankui
