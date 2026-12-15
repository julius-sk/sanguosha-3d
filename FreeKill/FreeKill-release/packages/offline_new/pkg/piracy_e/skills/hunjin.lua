
local hunjin = fk.CreateSkill{
  name = "ofl__hunjin",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__hunjin"] = "魂尽",
  [":ofl__hunjin"] = "限定技，回合结束时，你可以减至少1点体力上限并进行等量使用牌无次数限制的额外回合，所有额外回合结束时，你死亡。",

  ["#ofl__hunjin-invoke"] = "魂尽：减至少1点体力上限，进行等量使用牌无次数限制的额外回合，然后你死亡！",
}

hunjin:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and not player.dead then
      if player:getCurrentExtraTurnReason() == hunjin.name then
        return #table.filter(player.room.extra_turn_list or {}, function (dat)
          return dat.who == player and dat.reason == hunjin.name
        end) == 0
      else
        return player:hasSkill(hunjin.name) and player:usedSkillTimes(hunjin.name, Player.HistoryGame) == 0
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player:getCurrentExtraTurnReason() == hunjin.name and
      #table.filter(player.room.extra_turn_list or {}, function (dat)
          return dat.who == player and dat.reason == hunjin.name
        end) == 0 then
      return true
    else
      local room = player.room
      local n = room:askToNumber(player, {
        skill_name = hunjin.name,
        prompt = "#ofl__hunjin-invoke",
        min = 1,
        max = player.maxHp,
        cancelable = true,
      })
      if n then
        event:setCostData(self, { choice = n })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getCurrentExtraTurnReason() == hunjin.name and
      #table.filter(player.room.extra_turn_list or {}, function (dat)
        return dat.who == player and dat.reason == hunjin.name
      end) == 0 then
      room:killPlayer{ who = player }
    else
      local n = event:getCostData(self).choice
      room:changeMaxHp(player, -n)
      if player.dead then return end
      for _ = 1, n do
        player:gainAnExtraTurn(true, hunjin.name)
      end
    end
  end,
})

hunjin:addEffect("targetmod", {
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getCurrentExtraTurnReason() == hunjin.name
  end,
})

return hunjin
