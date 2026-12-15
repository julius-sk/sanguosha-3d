-- General: 威刘备 (tj095__weiliubei) / Skill: 仁毂 (tj095__rengu)
-- adapted from tenyear/pkg/tenyear_wei/skills/rengou.lua (FreeKill community package, GPL-3.0)
local tj095__rengu = fk.CreateSkill{
  name = "tj095__rengu",
  attached_skill_name = "tj095__rengu&",
}

Fk:loadTranslationTable{
  ["tj095__rengu"] = "仁毂",
  [":tj095__rengu"] = "其他蜀势力角色出牌阶段限一次，其可弃置1张牌并令你回复1点体力，然后你可令其发动一次至多摸2张牌的”烈骧”。",

}

tj095__rengu:addAcquireEffect(function (self, player)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player, false)) do
    if p.kingdom == "shu" then
      room:handleAddLoseSkills(p, "tj095__rengu&", nil, false, true)
    else
      room:handleAddLoseSkills(p, "-tj095__rengu&", nil, false, true)
    end
  end
end)

tj095__rengu:addEffect(fk.AfterPropertyChange, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player.kingdom == "shu" and table.find(room.alive_players, function (p)
      return p ~= player and p:hasSkill(tj095__rengu.name, true)
    end) then
      room:handleAddLoseSkills(player, "tj095__rengu&", nil, false, true)
    else
      room:handleAddLoseSkills(player, "-tj095__rengu&", nil, false, true)
    end
  end,
})

-- AI (batch3): let a friend use 烈骧.
tj095__rengu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local src = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[2]) or -1)
    return src ~= nil and ai:isFriend(src)
  end,
})

return tj095__rengu
