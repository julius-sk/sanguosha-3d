-- General: tj070__mousimashi (谋司马师)  Skill: tj070__zhenrao (震扰)
-- adapted from tenyear/pkg/tenyear_mou/skills/zhenrao.lua (GPL-3.0)
local tj070__zhenrao = fk.CreateSkill {
  name = "tj070__zhenrao",
}

Fk:loadTranslationTable{
  ["tj070__zhenrao"] = "震扰",
  [":tj070__zhenrao"] = "每回合每名角色限一次，当（你/其他角色）使用牌指定（其他角色/你）为目标后，你可以对（手牌数大于你的一名目标角色/使用者）造成1点伤害。",

  ["#tj070__zhenrao-invoke"] = "震扰：是否对 %dest 造成1点伤害？",
  ["#tj070__zhenrao-choose"] = "震扰：是否对其中一名角色造成1点伤害？",

}

tj070__zhenrao:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj070__zhenrao.name) then
      if target == player then
        return data.firstTarget and
          table.find(data.use.tos, function (p)
            return p:getHandcardNum() > player:getHandcardNum() and
              not p.dead and not table.contains(player:getTableMark("tj070__zhenrao-turn"), p.id)
          end)
      else
        return data.to == player and target:getHandcardNum() > player:getHandcardNum() and
          not target.dead and not table.contains(player:getTableMark("tj070__zhenrao-turn"), target.id)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = {}
    if target == player then
      targets = table.filter(data.use.tos, function (p)
        return p:getHandcardNum() > player:getHandcardNum() and
          not p.dead and not table.contains(player:getTableMark("tj070__zhenrao-turn"), p.id)
      end)
    else
      targets = {target}
    end
    if #targets == 1 then
      if room:askToSkillInvoke(player, {
        skill_name = tj070__zhenrao.name,
        prompt = "#tj070__zhenrao-invoke::"..targets[1].id,
      }) then
        event:setCostData(self, {tos = targets})
        return true
      end
    else
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj070__zhenrao-choose",
        skill_name = tj070__zhenrao.name,
      })
      if #to > 0 then
        event:setCostData(self, {tos = to})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:addTableMark(player, "tj070__zhenrao-turn", to.id)
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = tj070__zhenrao.name,
    }
  end,
})

-- AI：只对敌人造成伤害；多个可选时挑收益最高的敌人。
tj070__zhenrao:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or -1)
    return to ~= nil and ai:isEnemy(to)
  end,
})
tj070__zhenrao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
        end)
        if v > best_v then best, best_v = p, v end
      end
    end
    if best then return { best }, best_v end
    return {}, 0
  end,
})

return tj070__zhenrao
