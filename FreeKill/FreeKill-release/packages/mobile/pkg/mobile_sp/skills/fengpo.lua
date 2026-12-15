
local fengpo = fk.CreateSkill{
  name = "mobile__fengpo",
  max_branches_use_time = {
    ["mobile__fengpo1"] = {
      [Player.HistoryPhase] = 1
    },
    ["mobile__fengpo2"] = {
      [Player.HistoryPhase] = 1
    },
  },
}

Fk:loadTranslationTable{
  ["mobile__fengpo"] = "凤魄",
  [":mobile__fengpo"] = "每阶段每项限一次，你使用【杀】或【决斗】指定唯一目标后，你可以选择一项：1.摸X张牌；2.令此牌伤害+X"..
  "（X为你与目标<font color='red'>♦</font>牌数之和）。",

  ["mobile__fengpo1"] = "摸X张牌",
  ["mobile__fengpo2"] = "伤害+X",
  ["#mobile__fengpo-invoke"] = "凤魄：你可以对 %dest 发动“凤魄”，根据双方<font color='red'>♦</font>牌数执行一项",

  ["$mobile__fengpo1"] = "西凉铁骑、北地枪法，你如何能挡？",
  ["$mobile__fengpo2"] = "骏马银枪，敌莫敢当。",
}

fengpo:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengpo.name) and
      (data.card.trueName == "slash" or data.card.trueName == "duel") and
      data:isOnlyTarget(data.to) and
      not (player:isNude() and data.to:isNude())
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    for i = 1, 2 do
      if fengpo:withinBranchTimesLimit(player, "mobile__fengpo"..i, Player.HistoryPhase) then
        table.insert(choices, "mobile__fengpo"..i)
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = fengpo.name,
      prompt = "#mobile__fengpo-invoke::"..data.to.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.to }, history_branch = choice, })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local n = #table.filter(table.connect(player:getCardIds("he"), data.to:getCardIds("he")), function (id)
      return Fk:getCardById(id).suit == Card.Diamond
    end)
    if n > 0 then
      if event:getCostData(self).history_branch == "mobile__fengpo1" then
        player:drawCards(n, fengpo.name)
      else
        data.additionalDamage = (data.additionalDamage or 0) + n
      end
    end
  end,
}, { check_skill_limit = true })

return fengpo
