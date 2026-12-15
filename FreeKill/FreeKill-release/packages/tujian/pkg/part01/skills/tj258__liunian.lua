-- General: tj258__tenggongzhu (滕公主)  Skill: tj258__liunian (流年)
-- adapted from tenyear/pkg/tenyear_huicui/skills/liunian.lua (GPL-3.0)
local skill = fk.CreateSkill {
  name = "tj258__liunian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj258__liunian"] = "流年",
  [":tj258__liunian"] = "锁定技，牌堆每次洗牌后，你于当前回合结束时加1点体力上限，将体力值回复至体力上限然后本局游戏手牌上限+10。",
}

skill:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(skill.name) and player:getMark("tj258__liunian-turn") > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    -- once for every shuffle that happened this turn
    local n = player:getMark("tj258__liunian-turn")
    room:setPlayerMark(player, "tj258__liunian-turn", 0)
    for _ = 1, n do
      room:changeMaxHp(player, 1)
      if player.dead then return end
      if player:isWounded() then
        room:recover{
          who = player,
          num = player.maxHp - player.hp,
          recoverBy = player,
          skillName = skill.name,
        }
        if player.dead then return end
      end
      room:addPlayerMark(player, MarkEnum.AddMaxCards, 10)
    end
  end,
})

skill:addEffect(fk.AfterDrawPileShuffle, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(skill.name, true)
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "tj258__liunian-turn", 1)
  end,
})

return skill
