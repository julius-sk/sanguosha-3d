local jizhi = fk.CreateSkill {
  name = "mini__jizhit",
}

Fk:loadTranslationTable{
  ["mini__jizhit"] = "赍志",
  [":mini__jizhit"] = "每轮每名角色限一次，当你使用【杀】或【决斗】造成伤害后，你可以令一名角色的下个摸牌阶段摸牌数和"..
  "其下个出牌阶段使用【杀】的次数上限+2；当你死亡时，你可令一名其他角色获得此技能。",

  ["#mini__jizhit-invoke"] = "赍志：你可令其中一名角色下个摸牌阶段摸牌数和出牌阶段出【杀】次数+2",
  ["@mini__jizhit_draw"] = "摸牌数+",
  ["@mini__jizhit_slash-phase"] = "出杀次数+",
  ["#mini__jizhit-give"] = "赍志：你可令一名其他角色获得“赍志”",

  ["$mini__jizhit1"] = "若无四海之志，怎立不世之功！",
  ["$mini__jizhit2"] = "当借孙郎尺木，以筑九天之高！",
}

jizhi:addEffect(fk.Damage, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      data.card and
      table.contains({ "slash", "duel" }, data.card.trueName) and
      player:hasSkill(jizhi.name) and
      table.find(
        player.room.alive_players,
        function(p)
          return not table.contains(player:getTableMark("mini__jizhit-round-noclear"), p.id)
        end
      )
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = table.filter(room.alive_players, function(p) return
          not table.contains(player:getTableMark("mini__jizhit-round-noclear"), p.id)
        end),
        skill_name = jizhi.name,
        prompt = "#mini__jizhit-invoke",
      }
    )

    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      room:addTableMark(player, "mini__jizhit-round-noclear", tos[1].id)
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:addPlayerMark(to, "@mini__jizhit_draw", 2)
    player.room:addPlayerMark(to, "mini__jizhit_slash", 2)
  end,
})

jizhi:addEffect(fk.DrawNCards, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@mini__jizhit_draw") ~= 0
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + player:getMark("@mini__jizhit_draw")
    player.room:setPlayerMark(target, "@mini__jizhit_draw", 0)
  end
})

jizhi:addEffect(fk.EventPhaseStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("mini__jizhit_slash") > 0 and data.phase == Player.Play
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini__jizhit_slash-phase", player:getMark("mini__jizhit_slash"))
    player.room:setPlayerMark(player, "mini__jizhit_slash", 0)
  end,
})

jizhi:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope, card, to)
    return
      card and
      skill.trueName == "slash_skill" and
      scope == Player.HistoryPhase and
      player.phase == Player.Play and
      player:getMark("@mini__jizhit_slash-phase") > 0 and
      player:getMark("@mini__jizhit_slash-phase") or nil
  end
})

jizhi:addEffect(fk.Death, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jizhi.name, false, true) and #player.room.alive_players > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = room:getAlivePlayers(false),
        skill_name = jizhi.name,
        prompt = "#mini__jizhit-give",
      }
    )

    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:handleAddLoseSkills(to, "mini__jizhit")
  end,
})

jizhi:addLoseEffect(function(self, player, isDeath)
  if not isDeath then
    player.room:setPlayerMark(player, "mini__jizhit-round-noclear", 0)
  end
end)

return jizhi
