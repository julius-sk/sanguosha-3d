-- General: tj033__jiecaorui (界曹叡)  Skill: 兴衰
-- adapted from yj/pkg/yj2015/skills/xingshuai.lua (FreeKill community package, GPL-3.0)

local tj033__xingshuai = fk.CreateSkill {
  name = "tj033__xingshuai",
  tags = { Skill.Lord, Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj033__xingshuai"] = "兴衰",
  [":tj033__xingshuai"] = "主公技，限定技，当你进入濒死状态时，你可令其他魏势力角色依次选择是否令你回复1点体力，选择是的角色在此次濒死结算结束后受到1点无来源的伤害并摸一张牌。场上魏势力角色阵亡后，此技能视为未发动过。",

  ["#tj033__xingshuai-invoke"] = "兴衰：其他魏势力角色可以受到1点伤害，令你回复1点体力",
  ["#tj033__xingshuai-ask"] = "兴衰：你可以令 %dest 回复1点体力，结算后你受到1点无来源的伤害并摸一张牌",

}

tj033__xingshuai:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj033__xingshuai.name) and
      player:usedSkillTimes(tj033__xingshuai.name, Player.HistoryGame) == 0 and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return p.kingdom == "wei"
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj033__xingshuai.name,
      prompt = "#tj033__xingshuai-invoke",
    }) then
      local targets = table.filter(room:getOtherPlayers(player), function(p)
        return p.kingdom == "wei"
      end)
      event:setCostData(self, {tos = targets})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if p.kingdom == "wei" and
        room:askToSkillInvoke(p, {
          skill_name = tj033__xingshuai.name,
          prompt = "#tj033__xingshuai-ask::"..player.id
        }) then
        table.insert(targets, p)
      end
    end
    if #targets > 0 then
      room.logic:getCurrentEvent():findParent(GameEvent.Dying, true):addCleaner(function()
        for _, p in ipairs(targets) do
          if not p.dead then
            room:damage{
              to = p,
              damage = 1,
              skillName = tj033__xingshuai.name,
            }
            if not p.dead then
              p:drawCards(1, tj033__xingshuai.name)
            end
          end
        end
      end)
      for _, p in ipairs(targets) do
        if player.dead or not player:isWounded() then break end
        room:recover{
          who = player,
          num = 1,
          recoverBy = p,
          skillName = tj033__xingshuai.name,
        }
      end
    end
  end,
})

-- 场上魏势力角色阵亡后，此技能视为未发动过
tj033__xingshuai:addEffect(fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    return target.kingdom == "wei" and target ~= player and player:hasSkill(tj033__xingshuai.name, true) and
      player:usedSkillTimes(tj033__xingshuai.name, Player.HistoryGame) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player:setSkillUseHistory(tj033__xingshuai.name, 0, Player.HistoryGame)
  end,
})

-- AI：濒死的主公总是发动；被问到的魏势力角色是其队友且体力不低于2才同意（会受1点伤害）。
tj033__xingshuai:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber((ai.data[2] or ""):split(":")[3] or "")
    local lord = id and ai.room:getPlayerById(id)
    if not lord then return true end
    return ai:isFriend(lord) and ai.player.hp >= 2
  end,
})

return tj033__xingshuai
