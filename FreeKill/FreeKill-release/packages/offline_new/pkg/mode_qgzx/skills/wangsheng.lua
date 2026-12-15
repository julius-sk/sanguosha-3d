
local wangsheng = fk.CreateSkill {
  name = "wangsheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wangsheng"] = "往生",
  [":wangsheng"] = "锁定技，你的出牌阶段开始时，你视为使用一张【南蛮入侵】或【万箭齐发】。",

  ["#wangsheng-use"] = "往生：视为使用一张【南蛮入侵】或【万箭齐发】",

  ["$wangsheng"] = "前生今世，不过皆苦。",
}

wangsheng:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wangsheng.name) and player.phase == Player.Play and
      table.find({ "savage_assault", "archery_attack" }, function (name)
        return #Fk:cloneCard(name):getDefaultTarget(player) > 0
      end)
  end,
  on_use = function(self, event, target, player, data)
    player.room:askToUseVirtualCard(player, {
      name = { "savage_assault", "archery_attack" },
      skill_name = wangsheng.name,
      prompt = "#wangsheng-use",
      cancelable = false,
    })
  end,
})

return wangsheng
