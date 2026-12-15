local guanghui = fk.CreateSkill {
  name = "mhsj__guanghui",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mhsj__guanghui"] = "光辉",
  [":mhsj__guanghui"] = "锁定技，进入变身状态的角色使用牌不能被非变身状态的角色响应；当闪耀战姬造成伤害时，你获得1点魔力。",
}

guanghui:addEffect(fk.DamageCaused, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(guanghui.name) and
      (target.general:startsWith("mhsj2__") or target.deputyGeneral:startsWith("mhsj2__")) and
      player:getMark("@!mhsj_energy") < 5
  end,
  on_use = function (self, event, target, player, data)
    player.room:addPlayerMark(player, "@!mhsj_energy", 1)
  end,
})

guanghui:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(guanghui.name) and
      (target.general:startsWith("mhsj2__") or target.deputyGeneral:startsWith("mhsj2__"))
  end,
  on_use = function (self, event, target, player, data)
    for _, p in ipairs(player.room.alive_players) do
      if not p.general:startsWith("mhsj2__") and not p.deputyGeneral:startsWith("mhsj2__") then
        data:setDisresponsive(p)
      end
    end
  end,
})

return guanghui
