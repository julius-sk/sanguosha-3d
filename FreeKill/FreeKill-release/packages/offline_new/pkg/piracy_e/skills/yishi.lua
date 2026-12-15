local yishi = fk.CreateSkill {
  name = "mrss__yishi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mrss__yishi"] = "异蚀",
  [":mrss__yishi"] = "锁定技，当未来战士体力减少后，你获得等量的护甲；你每失去1点护甲，你获得1点能量。",
}

yishi:addEffect(fk.HpChanged, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(yishi.name) then
      if data.num < 0 and (target.general:startsWith("mrss2__") or target.deputyGeneral:startsWith("mrss2__")) then
        return true
      end
      if target == player and data.reason == "damage" and data.shield_lost > 0 and player:getMark("@@mrss__chaopin") == 0 then
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.num < 0 and (target.general:startsWith("mrss2__") or target.deputyGeneral:startsWith("mrss2__")) then
      room:changeShield(player, -data.num)
    end
    if target == player and data.reason == "damage" and data.shield_lost > 0 and player:getMark("@!mrss_energy") < 5 then
      room:addPlayerMark(player, "@!mrss_energy", math.min(data.shield_lost, 5 - player:getMark("@!mrss_energy")))
    end
  end,
})

return yishi
