local xianji = fk.CreateSkill{
  name = "ofl_ex2__xianji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_ex2__xianji"] = "先机",
  [":ofl_ex2__xianji"] = "锁定技，当你跳过一个阶段后，你弃一张牌，然后你可以使用之。",

  ["#ofl_ex2__xianji-discard"] = "先机：请弃置一张牌，然后你可以使用之",
  ["#ofl_ex2__xianji-use"] = "先机：你可以使用这张牌",

  ["$ofl_ex2__xianji1"] = "兵无常形，以诡诈为道。",
  ["$ofl_ex2__xianji2"] = "以水佐攻者强，以火佐攻者明。",
}

xianji:addEffect(fk.EventPhaseSkipped, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xianji.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = xianji.name,
      prompt = "#ofl_ex2__xianji-discard",
      cancelable = false,
    })
    if #card > 0 and not player.dead and table.contains(room.discard_pile, card[1]) then
      room:askToUseRealCard(player, {
        pattern = card,
        skill_name = xianji.name,
        prompt = "#ofl_ex2__xianji-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
          expand_pile = card,
        },
      })
    end
  end,
})

return xianji
