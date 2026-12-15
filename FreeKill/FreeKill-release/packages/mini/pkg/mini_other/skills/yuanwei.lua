
local yuanwei = fk.CreateSkill {
  name = "mini__yuanwei",
  dynamic_desc = function (self, player, lang)
    if player:usedSkillTimes("mini__yiyu", Player.HistoryGame) % 2 == 0 then
      return "mini__yiyu_even"
    else
      return "mini__yiyu_odd"
    end
  end,
}

Fk:loadTranslationTable{
  ["mini__yuanwei"] = "鸢尾",
  [":mini__yuanwei"] = "当你造成伤害后，你摸一张牌并获得一个“羽”；当你受到伤害后，你失去一个“羽”（你至多拥有五个“羽”）。"..
  "若你发动〖易羽〗次数为：偶数，每回合首次使用牌指定其他角色为目标后，你可以对其造成1点伤害，你的出牌阶段使用【杀】次数+X；"..
  "奇数，每回合首次使用牌指定自己为目标后，你摸两张牌，你的手牌上限+X（X为“羽”的数量）。",

  [":mini__yiyu_even"] = "当你造成伤害后，你摸一张牌并获得一个“羽”；当你受到伤害后，你失去一个“羽”（你至多拥有五个“羽”）。"..
  "若你发动〖易羽〗次数为："..
  "<font color=\"#E0DB2F\">偶数，每回合首次使用牌指定其他角色为目标后，你可以对其造成1点伤害，你的出牌阶段使用【杀】次数+X；</font>"..
  "奇数，每回合首次使用牌指定自己为目标后，你摸两张牌，你的手牌上限+X（X为“羽”的数量）。",
  [":mini__yiyu_odd"] = "当你造成伤害后，你摸一张牌并获得一个“羽”；当你受到伤害后，你失去一个“羽”（你至多拥有五个“羽”）。"..
  "若你发动〖易羽〗次数为："..
  "偶数，每回合首次使用牌指定其他角色为目标后，你可以对其造成1点伤害，你的出牌阶段使用【杀】次数+X；"..
  "<font color=\"#E0DB2F\">奇数，每回合首次使用牌指定自己为目标后，你摸两张牌，你的手牌上限+X</font>（X为“羽”的数量）。",

  ["@mini__yuanwei"] = "羽",
  ["#mini__yuanwei-invoke"] = "鸢尾：是否对目标角色造成1点伤害？",

  ["$mini__yiyu1"] = "今日一战，当重铸荣光。",
  ["$mini__yiyu2"] = "这一切，都是为了我们的荣耀。",
}

yuanwei:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuanwei.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, yuanwei.name)
    if not player.dead and player:getMark("@mini__yuanwei") < 5 and player:getMark("mini__yiyu") == 0 then
      room:addPlayerMark(player, "@mini__yuanwei", 1)
      room:setPlayerMark(player, "mini__yiyu_max", math.max(player:getMark("@mini__yuanwei"), player:getMark("mini__yiyu_max")))
    end
  end,
})

yuanwei:addEffect(fk.Damaged, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuanwei.name) and
      player:getMark("@mini__yuanwei") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:removePlayerMark(player, "@mini__yuanwei", 1)
  end,
})

yuanwei:addEffect(fk.TargetSpecified, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    if target == player and player:hasSkill(yuanwei.name) and data.firstTarget then
      local use_events = {}
      if player:usedSkillTimes("mini__yiyu", Player.HistoryGame) % 2 == 0 then
        if table.find(data.use.tos, function (p)
          return p ~= player and not p.dead
        end) then
          use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
            return e.data.from == player and
              table.find(e.data.tos, function (p)
                return p ~= player
              end) ~= nil
          end, Player.HistoryTurn)
        end
      elseif table.contains(data.use.tos, player) then
        use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
          return e.data.from == player and table.contains(e.data.tos, player)
        end, Player.HistoryTurn)
      end
      return #use_events > 0 and use_events[1] == player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    end
  end,
  on_cost = function (self, event, target, player, data)
    if player:usedSkillTimes("mini__yiyu", Player.HistoryGame) % 2 == 1 then
      return true
    else
      return player.room:askToSkillInvoke(player, {
        skill_name = yuanwei.name,
        prompt = "#mini__yuanwei-invoke",
      })
    end
  end,
  on_use = function (self, event, target, player, data)
    if player:usedSkillTimes("mini__yiyu", Player.HistoryGame) % 2 == 1 then
      player:drawCards(2, yuanwei.name)
    else
      local room = player.room
      for _, p in ipairs(room:getOtherPlayers(player, false)) do
        if table.contains(data.use.tos, p) and not p.dead then
          room:damage{
            from = player,
            to = p,
            damage = 1,
            skillName = yuanwei.name,
          }
        end
      end
    end
  end,
})

yuanwei:addEffect("targetmod", {
  residue_func = function (self, player, skill, scope, card, to)
    if player:hasSkill(yuanwei.name) and card and card.trueName == "slash" and
      player:usedSkillTimes("mini__yiyu", Player.HistoryGame) % 2 == 0 then
      return player:getMark("@mini__yuanwei")
    end
  end,
})

yuanwei:addEffect("maxcards", {
  correct_func = function (self, player)
    if player:hasSkill(yuanwei.name) and
      player:usedSkillTimes("mini__yiyu", Player.HistoryGame) % 2 == 1 then
      return player:getMark("@mini__yuanwei")
    end
  end,
})

return yuanwei
