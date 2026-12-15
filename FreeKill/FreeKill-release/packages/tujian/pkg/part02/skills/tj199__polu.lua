-- General: 谋孙坚 (tj199__mousunjian) / Skill: 破虏 (tj199__polu)
-- original; 阴阳鱼 is provided by the helper skill "tj02__yinyangfish&"
local polu = fk.CreateSkill {
  name = "tj199__polu",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["tj199__polu"] = "破虏",
  [":tj199__polu"] = "主公技，当吴势力角色杀死一名角色或死亡后，你可以令一名任意吴势力角色获得一个阴阳和一点护甲并增加一点体力上限。",

  ["#tj199__polu-choose"] = "破虏：你可以令一名吴势力角色获得一个“阴阳鱼”和1点护甲，并加1点体力上限",
}

polu:addEffect(fk.Deathed, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(polu.name) and
      (target.kingdom == "wu" or (data.killer and data.killer.kingdom == "wu")) and
      table.find(player.room.alive_players, function (p)
        return p.kingdom == "wu"
      end)
  end,
  trigger_times = function(self, event, target, player, data)
    -- both conditions at once (a Wu player kills a Wu player) trigger twice
    if target.kingdom == "wu" and data.killer and data.killer.kingdom == "wu" then
      return 2
    end
    return 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return p.kingdom == "wu"
    end)
    if #targets == 0 then return false end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj199__polu-choose",
      skill_name = polu.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addPlayerMark(to, "@tj02__yinyangfish", 1)
    room:handleAddLoseSkills(to, "tj02__yinyangfish&", nil, false, true)
    if to.dead then return end
    room:changeShield(to, 1)
    if to.dead then return end
    room:changeMaxHp(to, 1)
  end,
})

-- AI: the Wu friend (myself included) with the lowest hp
polu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p.hp < best.hp) then best = p end
    end
    return best and { best } or {}, 1
  end,
})

return polu
