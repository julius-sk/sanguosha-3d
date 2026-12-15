-- General: 杨奉 (tj382__yangfeng) / Skill: 逐波 (tj382__zhubo)
-- adapted from tenyear/pkg/tenyear_mou/skills/zhubo.lua (GPL-3.0)
local tj382__zhubo = fk.CreateSkill {
  name = "tj382__zhubo",
  dynamic_desc = function (self, player, lang)
    if player:getMark("tj382__qijue") == 1 then
      return "tj382__zhubo_inner1"
    elseif player:getMark("tj382__qijue") == 2 then
      return "tj382__zhubo_inner2"
    end
  end,
}

Fk:loadTranslationTable{
  ["tj382__zhubo"] = "逐波",
  [":tj382__zhubo"] = "每回合限一次，当一名角色于其出牌阶段外造成伤害时，你可以失去1点体力并选择一项：1.与其各摸两张牌；2.令此伤害+1。",

  [":tj382__zhubo_inner1"] = "每回合限一次，一名角色于其出牌阶段外受到伤害时，你可以失去1点体力并选择一项：1.你与其各摸两张牌；2.此伤害+1。",
  [":tj382__zhubo_inner2"] = "每回合限一次，你于回合外造成或受到伤害时，你可以选择一项：1.你与其各摸两张牌；2.此伤害+1。",

  ["#tj382__zhubo-invoke"] = "逐波：你可以失去1点体力并选择一项",
  ["#tj382__zhubo_update-invoke"] = "逐波：你可以选择一项",
  ["tj382__zhubo_draw"] = "你与%dest各摸两张牌",
  ["tj382__zhubo_damage"] = "此伤害+1",

}

local spec = {
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      skill_name = tj382__zhubo.name,
      prompt = player:getMark("tj382__qijue") == 2 and "#tj382__zhubo_update-invoke" or "#tj382__zhubo-invoke",
      choices = { "tj382__zhubo_draw::"..target.id, "tj382__zhubo_damage" },
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("tj382__qijue") < 2 then
      room:loseHp(player, 1, tj382__zhubo.name, player)
    end
    local choice = event:getCostData(self).choice
    if choice == "tj382__zhubo_damage" then
      data:changeDamage(1)
    else
      if not player.dead then
        player:drawCards(2, tj382__zhubo.name)
      end
      if not target.dead then
        target:drawCards(2, tj382__zhubo.name)
      end
    end
  end,
}

tj382__zhubo:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj382__zhubo.name) and
      target and player:usedSkillTimes(tj382__zhubo.name, Player.HistoryTurn) == 0 then
      if player:getMark("tj382__qijue") == 0 then
        return target.phase ~= Player.Play and player.hp > 0
      elseif player:getMark("tj382__qijue") == 2 then
        return target == player and player.room:getCurrent() ~= player
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj382__zhubo:addEffect(fk.DamageInflicted, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj382__zhubo.name) and
      player:usedSkillTimes(tj382__zhubo.name, Player.HistoryTurn) == 0 then
      if player:getMark("tj382__qijue") == 1 then
        return target.phase ~= Player.Play and player.hp > 0
      elseif player:getMark("tj382__qijue") == 2 then
        return target == player and player.room:getCurrent() ~= player
      end
    end
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- AI：推演两项的收益（要失去体力时算上这 1 点体力），取正收益较高的一项；
-- 要失去体力时还要求自己体力至少 3，或这次 +1 能直接打死敌人。
tj382__zhubo:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
    if not e then return { "Cancel" }, 0 end
    local data = e.data
    local player = ai.player
    local cost = player:getMark("tj382__qijue") < 2
    local function base(logic)
      if cost then logic:loseHp(player, 1, self.skill_name) end
    end
    local best, best_v = "Cancel", 0
    for _, c in ipairs(choices) do
      local v
      if c == "tj382__zhubo_damage" then
        if data.to and not data.to.dead then
          v = ai:getBenefitOfEvents(function(logic)
            base(logic)
            logic:damage { from = data.from, to = data.to, damage = 1, skillName = self.skill_name }
          end)
          if cost and player.hp < 3 and not (ai:isEnemy(data.to) and data.to.hp <= data.damage + 1) then v = 0 end
        end
      elseif c:startsWith("tj382__zhubo_draw") then
        local other = c:split(":")[3]
        other = other and ai.room:getPlayerById(tonumber(other))
        v = ai:getBenefitOfEvents(function(logic)
          base(logic)
          logic:drawCards(player, 2, self.skill_name)
          if other and not other.dead then logic:drawCards(other, 2, self.skill_name) end
        end)
        if cost and player.hp < 3 then v = 0 end
      end
      if v and v > best_v then best, best_v = c, v end
    end
    return { best }, best_v
  end,
})

return tj382__zhubo
