-- General: 贺齐 (tj235__heqi) / Skill: 短兵 (tj235__duanbing), derived skill of 绮胄 (tj235__qizhou)
-- adapted from ol/pkg/xinghe/skills/duanbing.lua (FreeKill community package, GPL-3.0)
local duanbing = fk.CreateSkill{
  name = "tj235__duanbing",
}

Fk:loadTranslationTable{
  ["tj235__duanbing"] = "短兵",
  [":tj235__duanbing"] = "你使用【杀】时可以多选择一名距离为1的角色为目标；你对距离为1的角色使用【杀】需要两张【闪】才能抵消。",

  ["#tj235__duanbing-choose"] = "短兵：你可以额外选择一名距离为1的角色为此【杀】目标",

}

duanbing:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duanbing.name) and data.card.trueName == "slash" and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return player:distanceTo(p) == 1 and table.contains(data:getExtraTargets(), p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return player:distanceTo(p) == 1 and table.contains(data:getExtraTargets(), p)
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = duanbing.name,
      prompt = "#tj235__duanbing-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, {tos = tos})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:addTarget(event:getCostData(self).tos[1])
  end,
})
duanbing:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duanbing.name) and data.card.trueName == "slash" and
      player:distanceTo(data.to) == 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    data:setResponseTimes(2)
  end,
})

-- AI: add an enemy at distance 1 as an extra 【杀】 target
duanbing:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    return {}, 0
  end,
})

return duanbing
