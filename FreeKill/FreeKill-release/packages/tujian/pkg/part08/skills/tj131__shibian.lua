-- General: 谋吴懿 (tj131__mouwuyi)
-- Skill: 识变 (tj131__shibian)
-- adapted from tenyear/pkg/tenyear_mou/skills/shibianw.lua

local tj131__shibian = fk.CreateSkill {
  name = "tj131__shibian",
}

Fk:loadTranslationTable {
  ["tj131__shibian"] = "识变",
  [":tj131__shibian"] = "每轮开始时，你可以选择一名其他角色：本轮其攻击范围内的角色视为在你的攻击范围内，且你使用【杀】与普通锦囊牌可以多指定其攻击范围内的一名角色为目标。",

  ["#tj131__shibian-invoke"] = "识变：选择一名角色，本轮其攻击范围内的角色视为在你的攻击范围内",
  ["@[chara]tj131__shibian-round"] = "识变",
  ["#tj131__shibian-choose"] = "识变：你可以为%arg额外指定一个目标",

}

tj131__shibian:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj131__shibian.name) and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = tj131__shibian.name,
      prompt = "#tj131__shibian-invoke",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:setPlayerMark(player, "@[chara]tj131__shibian-round", to.id)
  end,
})

tj131__shibian:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return player:getMark("@[chara]tj131__shibian-round") == target.id
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@[chara]tj131__shibian-round", 0)
  end,
})

tj131__shibian:addEffect("atkrange", {
  within_func = function(self, from, to)
    if from:getMark("@[chara]tj131__shibian-round") ~= 0 then
      return Fk:currentRoom():getPlayerById(from:getMark("@[chara]tj131__shibian-round")):inMyAttackRange(to, nil, nil, { self.name })
    end
  end,
})

tj131__shibian:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj131__shibian.name) and
        (data.card.trueName == "slash" or data.card:isCommonTrick()) and
        player:getMark("@[chara]tj131__shibian-round") ~= 0 and
        table.find(data:getExtraTargets({ bypass_distances = true }), function(p)
          return player.room:getPlayerById(player:getMark("@[chara]tj131__shibian-round")):inMyAttackRange(p)
        end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data:getExtraTargets({ bypass_distances = true }), function(p)
      return room:getPlayerById(player:getMark("@[chara]tj131__shibian-round")):inMyAttackRange(p)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj131__shibian-choose:::" .. data.card:toLogString(),
      skill_name = tj131__shibian.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:addTarget(event:getCostData(self).tos[1])
  end,
})

-- 每轮开始：借攻击范围内敌人最多的那名角色的攻击范围；
-- 额外目标：按这张牌对各候选的收益挑最好的（有害牌就挑敌人），收益不为正就不加
tj131__shibian:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local room, player = ai.room, ai.player
    if (ai.data[2] or ""):startsWith("#tj131__shibian-invoke") then
      local best, best_n = nil, 0
      for _, p in ipairs(ai:getEnabledTargets()) do
        local n = #table.filter(room.alive_players, function(q)
          return q ~= player and ai:isEnemy(q) and p:inMyAttackRange(q)
        end)
        if n > best_n then best, best_n = p, n end
      end
      if best then return { best }, best_n end
      return {}, 0
    end
    local use = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not use then return {}, 0 end
    local card = use.data.card
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      cancelable = true, max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:useCard { from = player, tos = { p }, card = card }
      end,
    }
  end,
})

return tj131__shibian
