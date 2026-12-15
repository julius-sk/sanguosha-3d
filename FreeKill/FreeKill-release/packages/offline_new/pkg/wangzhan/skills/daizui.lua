
local daizui = fk.CreateSkill {
  name = "wzzz__daizui",
  tags = { Skill.Limited },
  add_skills = { "daoshu" },
}

Fk:loadTranslationTable{
  ["wzzz__daizui"] = "戴罪",
  [":wzzz__daizui"] = "限定技，当你受到致命伤害时，你可以对伤害来源发动一次〖盗书〗，若本次〖盗书〗你对其造成了伤害，" ..
  "则防止你受到的致命伤害。",

  ["#wzzz__daizui-invoke"] = "戴罪：你可以对 %dest 发动“盗书”，若对其造成伤害则防止你受到的致命伤害",

  ["$wzzz__daizui1"] = "望丞相权且记过，容干将功折罪啊！",
  ["$wzzz__daizui2"] = "干，谢丞相不杀之恩！",
}

daizui:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(daizui.name) and
      player:usedSkillTimes(daizui.name, Player.HistoryGame) == 0 and
      player.hp <= data.damage and
      data.from and data.from ~= player and not data.from:isKongcheng()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      skill_name = daizui.name,
      prompt = "#wzzz__daizui-invoke::"..data.from.id,
      choices = { "log_spade", "log_club", "log_heart", "log_diamond" },
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.from }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skill = Fk.skills["daoshu"]
    skill.interaction = skill.interaction or {}
    skill.interaction.data = event:getCostData(self).choice
    skill:onUse(room, {
      from = player,
      tos = { data.from },
    })
    if player:getMark("wzzz__daizui-phase") > 0 then
      room:setPlayerMark(player, "wzzz__daizui-phase", 0)
      data:preventDamage()
    end
  end,
})

daizui:addEffect(fk.Damage, {
  can_refresh = function (self, event, target, player, data)
    if target == player and data.skillName == "daoshu" then
      local effect_event = player.room.logic:getCurrentEvent():findParent(GameEvent.SkillEffect, true, 2)
      return effect_event and effect_event.data.skill:getSkeleton() == daizui
    end
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "wzzz__daizui-phase", 1)
  end,
})

return daizui
