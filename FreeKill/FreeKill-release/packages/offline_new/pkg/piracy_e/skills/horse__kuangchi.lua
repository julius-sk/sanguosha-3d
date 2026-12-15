local kuangchi = fk.CreateSkill {
  name = "horse__kuangchi",
}

Fk:loadTranslationTable {
  ["horse__kuangchi"] = "狂驰",
  [":horse__kuangchi"] = "当你杀死一名角色后，你可以选择一张“赛马”代替其武将牌进行游戏，其胜利条件与你相同。",

  ["#horse__kuangchi-invoke"] = "狂驰：是否选择一张“赛马”，令 %dest 替换为此武将牌且胜利条件改为与你相同？",
}

kuangchi:addEffect(fk.Deathed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(kuangchi.name) and data.killer == player and target.dead and
      #player:getTableMark("@&horse__tuanlian") > 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = kuangchi.name,
      prompt = "#horse__kuangchi-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local new_general = room:askToChooseGeneral(player, {
      generals = player:getTableMark("@&horse__tuanlian"),
      n = 1,
    })
    room:removeTableMark(player, "@&horse__tuanlian", new_general)
    room:returnToGeneralPile({ target.general })
    room:setPlayerProperty(target, "general", new_general)
    if target.deputyGeneral ~= "" then
      room:returnToGeneralPile({ target.deputyGeneral })
      room:setPlayerProperty(target, "deputyGeneral", "")
    end
    room:prepareGeneral(target, new_general, "", true)
    room:setPlayerProperty(target, "kingdom", Fk.generals[new_general].kingdom)
    room:askToChooseKingdom({target})
    room:setPlayerProperty(target, "dead", false)
    target._splayer:setDied(false)
    room:setPlayerProperty(target, "dying", false)
    room:setPlayerProperty(target, "maxHp", Fk.generals[new_general].maxHp)
    room:setPlayerProperty(target, "hp", Fk.generals[new_general].hp)
    table.insertIfNeed(room.alive_players, target)
    room:sendLog {
      type = "#Revive",
      from = target.id,
    }
    local role = player.role
    if role == "lord" then
      role = "loyalist"
    end
    room:setPlayerProperty(target, "role_shown", player.role_shown)
    room:changeRole(target, role)
    local skills = Fk.generals[new_general]:getSkillNameList(target.role == "lord")
    for _, s in ipairs(target:getSkillNameList()) do
      table.insert(skills, "-"..s)
    end
    room:handleAddLoseSkills(target, table.concat(skills, "|"), nil, false, true)
    table.every(room.alive_players, function(p)
      if room:getSettings("gameMode") == "m_2v2_mode" then
        if target.role ~= p.role then
          if target:isBuddy(p) then target:removeBuddy(p) end
          if p:isBuddy(target) then p:removeBuddy(target) end
        end
        if target.role == p.role then
          if not target:isBuddy(p) then target:addBuddy(p) end
          if not p:isBuddy(target) then p:addBuddy(target) end
        end
        return true
      else
        return false
      end
    end)
    room.logic:trigger(fk.AfterPlayerRevived, target, {
      who = target,
      reason = kuangchi.name,
    })
  end,
})

return kuangchi
