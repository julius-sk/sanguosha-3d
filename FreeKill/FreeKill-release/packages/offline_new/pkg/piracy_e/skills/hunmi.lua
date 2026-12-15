
local hunmi = fk.CreateSkill {
  name = "hunmi",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["hunmi"] = "魂迷",
  [":hunmi"] = "限定技，结束阶段，你可以令所有“提线”角色于本回合后依次执行一个额外回合，且改为你操控。",

  ["#hunmi-invoke"] = "魂迷：操纵所有“提线”角色执行一个额外回合！",
}

hunmi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hunmi.name) and player.phase == Player.Finish and
      table.find(player.room:getAlivePlayers(false), function (p)
        return table.find(p:getEquipCards(Card.SubtypeTreasure), function (c)
          return c.name == "qiansiweiyang"
        end) ~= nil
      end) and
      player:usedSkillTimes(hunmi.name, Player.HistoryGame) == 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
        skill_name = hunmi.name,
      }) then
      local tos = table.filter(room:getAlivePlayers(), function (p)
        return table.find(p:getEquipCards(Card.SubtypeTreasure), function (c)
          return c.name == "qiansiweiyang"
        end) ~= nil
      end)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local targets = event:getCostData(self).tos or {}
    targets = table.reverse(targets)
    for _, p in ipairs(targets) do
      p:gainAnExtraTurn(true, hunmi.name, nil, { hunmi = player })
    end
  end,
})

hunmi:addEffect(fk.BeforeTurnStart, {
  can_refresh = function (self, event, target, player, data)
    return data.extra_data and data.extra_data.hunmi == player
  end,
  on_refresh = function (self, event, target, player, data)
    player:control(target)
  end,
})

hunmi:addEffect(fk.TurnEnd, {
  can_refresh = function (self, event, target, player, data)
    return data.extra_data and data.extra_data.hunmi == player
  end,
  on_refresh = function (self, event, target, player, data)
    player:uncontrol(target)
  end,
})

return hunmi
