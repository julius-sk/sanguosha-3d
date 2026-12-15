-- General: 威曹丕 (tj016__weicaopi)
-- Skill: 颂威 (tj016__songwei)
-- adapted from tenyear/pkg/tenyear_wei/skills/jiweic.lua (GPL-3.0)
local songwei = fk.CreateSkill {
  name = "tj016__songwei",
  tags = { Skill.Lord },
  attached_skill_name = "tj016__songwei&",
}

Fk:loadTranslationTable{
  ["tj016__songwei"] = "颂威",
  [":tj016__songwei"] = "主公技，其他魏势力角色的出牌阶段限一次，其可以令你重铸一张牌且你下次受到的该颜色的牌的伤害-1，然后你可以令其发动一次至多弃置3张牌的“典论”。",

  ["@tj016__songwei"] = "颂威",
}

songwei:addAcquireEffect(function (self, player)
  local room = player.room
  for _, p in ipairs(room:getOtherPlayers(player, false)) do
    if p.kingdom == "wei" then
      room:handleAddLoseSkills(p, "tj016__songwei&", nil, false, true)
    else
      room:handleAddLoseSkills(p, "-tj016__songwei&", nil, false, true)
    end
  end
end)

songwei:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj016__songwei", 0)
end)

songwei:addEffect(fk.AfterPropertyChange, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player.kingdom == "wei" and table.find(room.alive_players, function (p)
      return p ~= player and p:hasSkill(songwei.name, true)
    end) then
      room:handleAddLoseSkills(player, "tj016__songwei&", nil, false, true)
    else
      room:handleAddLoseSkills(player, "-tj016__songwei&", nil, false, true)
    end
  end,
})

-- the next damage from a card of a recorded color is reduced by 1
songwei:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.card and
      table.contains(player:getTableMark("@tj016__songwei"), data.card:getColorString())
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:removeTableMark(player, "@tj016__songwei", data.card:getColorString())
    data:changeDamage(-1)
  end,
})

return songwei
