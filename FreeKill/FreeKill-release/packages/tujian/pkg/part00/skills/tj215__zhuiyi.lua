-- General: 界步练师 (tj215__jiebulianshi)
-- Skill: 追忆 (tj215__zhuiyi)
-- adapted from yj/pkg/yj2012/skills/zhuiyi.lua (GPL-3.0)
local tj215__zhuiyi = fk.CreateSkill {
  name = "tj215__zhuiyi",
}

Fk:loadTranslationTable{
  ["tj215__zhuiyi"] = "追忆",
  [":tj215__zhuiyi"] = "当你死亡时，你可以令一名其他角色（杀死你的角色除外）摸X张牌并回复1点体力（X为场上角色数）。",

  ["#tj215__zhuiyi-choose"] = "追忆：你可以令一名其他角色摸%arg张牌并回复1点体力",
}

tj215__zhuiyi:addEffect(fk.Death, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj215__zhuiyi.name, false, true) and
      table.find(player.room.alive_players, function (p)
        return p ~= data.killer
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.simpleClone(room.alive_players)
    table.removeOne(targets, data.killer)
    local to = room:askToChoosePlayers(player, {
      skill_name = tj215__zhuiyi.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#tj215__zhuiyi-choose:::" .. #room.alive_players,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    to:drawCards(#room.alive_players, tj215__zhuiyi.name)
    if not to.dead then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = tj215__zhuiyi.name,
      }
    end
  end,
})

-- AI：给体力最少的友方
tj215__zhuiyi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and p ~= ai.player and (not best or p.hp < best.hp) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj215__zhuiyi
