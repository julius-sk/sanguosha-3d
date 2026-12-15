
local saxue = fk.CreateSkill{
  name = "saxue",
}

Fk:loadTranslationTable{
  ["saxue"] = "灑血",
  [":saxue"] = "准备阶段，你可以横置两名角色，然后令一名其他角色对你和其造成共计2点火焰伤害。",

  ["#saxue-chain"] = "灑血：你可以横置两名角色，然后令一名其他角色对你和其造成共计2点火焰伤害",
  ["#saxue-choose"] = "灑血：令一名其他角色对你和其造成共计2点火焰伤害",
  ["saxue1"] = "对%src造成2点火焰伤害",
  ["saxue2"] = "对你和%src各造成1点火焰伤害",
  ["saxue3"] = "对你造成2点火焰伤害",
}

saxue:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(saxue.name) and player.phase == Player.Start and
      #table.filter(player.room.alive_players, function(p)
        return not p.chained
      end) > 1
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p)
      return not p.chained
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 2,
      max_num = 2,
      targets = targets,
      skill_name = saxue.name,
      prompt = "#saxue-chain",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _ , p in ipairs(event:getCostData(self).tos) do
      if not p.dead then
        p:setChainState(true)
      end
    end
    if player.dead or #room:getOtherPlayers(player, false) == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = saxue.name,
      prompt = "#saxue-choose",
      cancelable = false,
    })[1]
    local choice = room:askToChoice(to, {
      skill_name = saxue.name,
      choices = { "saxue1:"..player.id, "saxue2:"..player.id, "saxue3" },
    })
    if choice:startsWith("saxue1") then
      room:damage{
        from = to,
        to = player,
        damage = 2,
        damageType = fk.FireDamage,
        skillName = saxue.name,
      }
    elseif choice:startsWith("saxue2") then
      room:damage{
        from = to,
        to = player,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = saxue.name,
      }
      if not to.dead then
        room:damage{
          from = to,
          to = to,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = saxue.name,
        }
      end
    else
      room:damage{
        from = to,
        to = to,
        damage = 2,
        damageType = fk.FireDamage,
        skillName = saxue.name,
      }
    end
  end,
})

return saxue
