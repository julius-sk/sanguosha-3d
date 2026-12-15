
local yuli = fk.CreateSkill {
  name = "mini__yuli",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mini__yuli"] = "渔利",
  [":mini__yuli"] = "锁定技，你【酒】的效果改为持续到你使用下一张【杀】；"..
  "其他角色的回合结束时，若其本回合未使用过【酒】，你可以对其使用一张【杀】。",

  ["#mini__yuli-use"] = "渔利：你可以对 %dest 使用一张【杀】",

  ["$mini__yuli1"] = "作为一个绅士，不能失去了体面。",
  ["$mini__yuli2"] = "送到手里的东西岂能不要？",
}

yuli:addEffect(fk.TurnEnd, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(yuli.name) and player.drank > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, yuli.name, player.drank)
  end,
})

yuli:addEffect(fk.EventTurnChanging, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark(yuli.name) ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    player.drank = player.drank + player:getMark(yuli.name)
    room:broadcastProperty(player, "drank")
    room:setPlayerMark(player, yuli.name, 0)
  end,
})

yuli:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(yuli.name) and
      not target.dead and
      #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        return e.data.from == target and e.data.card.name == "analeptic"
      end, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseCard(player, {
      pattern = "slash",
      prompt = "#mini__yuli-use::"..target.id,
      extra_data = {
        must_targets = { target.id },
        bypass_distances = true,
        bypass_times = true,
      },
      skill_name = yuli.name,
    })
    if use then
      use.extraUse = true
      room:useCard(use)
    end
  end,
})

return yuli
