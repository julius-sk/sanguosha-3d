-- General: 董绾 (tj345__dongwan) / Skill: 生妒 (tj345__shengdu)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shengdu.lua (FreeKill community package, GPL-3.0)
local tj345__shengdu = fk.CreateSkill {
  name = "tj345__shengdu",
}

Fk:loadTranslationTable{
  ["tj345__shengdu"] = "生妒",
  [":tj345__shengdu"] = "回合开始时，你可以令一名其他角色获得1个“生妒”标记（有“生妒”标记角色于其摸牌阶段摸牌后，你摸标记数乘以摸牌数张牌，然后移去其的“生妒”标记）。",

  ["#tj345__shengdu-choose"] = "生妒：你可以令一名其他角色获得1个“生妒”标记，其摸牌阶段摸牌后，你摸标记数×摸牌数张牌",
  ["@tj345__shengdu"] = "生妒",

}

tj345__shengdu:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj345__shengdu.name) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = room:getOtherPlayers(player, false)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj345__shengdu-choose",
      skill_name = tj345__shengdu.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(event:getCostData(self).tos[1], "@tj345__shengdu")
  end,
})

tj345__shengdu:addEffect(fk.AfterDrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj345__shengdu.name) and target:getMark("@tj345__shengdu") > 0 and data.n > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(data.n * target:getMark("@tj345__shengdu"), tj345__shengdu.name)
    room:setPlayerMark(target, "@tj345__shengdu", 0)
  end,
})

tj345__shengdu:addLoseEffect(function (self, player, is_death)
  local room = player.room
  if not table.find(room:getOtherPlayers(player, false), function (p)
    return p:hasSkill(tj345__shengdu.name, true)
  end) then
    for _, p in pairs(room.alive_players) do
      room:setPlayerMark(p, "@tj345__shengdu", 0)
    end
  end
end)

-- AI: free value; stack onto the player with the most marks, else the next player to draw
tj345__shengdu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local best = ai.player:getNextAlive()
    if not table.contains(targets, best) then best = targets[1] end
    for _, p in ipairs(targets) do
      if p:getMark("@tj345__shengdu") > best:getMark("@tj345__shengdu") then best = p end
    end
    return best and { best } or {}, 1
  end,
})

return tj345__shengdu
