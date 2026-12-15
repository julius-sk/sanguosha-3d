
local choumang = fk.CreateSkill {
  name = "ofl__choumang",
}

Fk:loadTranslationTable{
  ["ofl__choumang"] = "仇铓",
  [":ofl__choumang"] = "你使用【杀】指定目标后，可以选择一项：1.令此【杀】伤害+1；2.选择一名其他角色成为此【杀】的额外目标。"..
  "背水：你废除一个装备栏。",

  ["ofl__choumang_damage"] = "此【杀】伤害+1",
  ["ofl__choumang_add"] = "额外指定一个目标",
  ["ofl__choumang_beishui"] = "背水：废除一个装备栏",
  ["#ofl__choumang-invoke"] = "仇铓：你可以选择一项",
  ["#ofl__choumang-choose"] = "仇铓：选择一名其他角色成为此【杀】的额外目标",
  ["#ofl__choumang-choice"] = "仇铓：废除一个装备栏",
}

choumang:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(choumang.name) and
      data.card.trueName == "slash" and data.firstTarget
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = { "ofl__choumang_damage" }
    if #data:getExtraTargets({ bypass_distances = true }) > 0 then
      table.insert(choices, "ofl__choumang_add")
      if #player:getAvailableEquipSlots() > 0 then
        table.insert(choices, "ofl__choumang_beishui")
      end
    end
    local choice = room:askToChoice(player,{
      choices = choices,
      skill_name = choumang.name,
      prompt = "#ofl__choumang-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice ~= "ofl__choumang_add" then
      data.use.additionalDamage = (data.use.additionalDamage or 0) + 1
    end
    if choice ~= "ofl__choumang_damage" then
      local targets = data:getExtraTargets({ bypass_distances = true })
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#ofl__choumang-choose",
          skill_name = choumang.name,
          cancelable = false,
        })[1]
        data:addTarget(to)
      end
    end
    if choice == "ofl__choumang_beishui" then
      choice = room:askToChoice(player, {
        choices = player:getAvailableEquipSlots(),
        skill_name = choumang.name,
        prompt = "#ofl__choumang-choice",
      })
      room:abortPlayerArea(player, choice)
    end
  end,
})

return choumang
