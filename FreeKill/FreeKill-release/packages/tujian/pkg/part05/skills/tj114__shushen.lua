-- 甘夫人 (tj114__ganfuren) / 淑慎 (tj114__shushen)
-- original (recover part modelled on sp/pkg/sp/skills/shushen.lua, GPL-3.0)

local tj114__shushen = fk.CreateSkill {
  name = "tj114__shushen",
}

Fk:loadTranslationTable{
  ["tj114__shushen"] = "淑慎",
  [":tj114__shushen"] = "当一名角色受到伤害时，你可以失去1点体力并防止此伤害，然后你与其各摸一张牌；当你回复1点体力后，你可以令一名其他角色摸一张牌。",

  ["#tj114__shushen-invoke"] = "淑慎：你可以失去1点体力，防止 %dest 受到的%arg点伤害，然后你与其各摸一张牌",
  ["#tj114__shushen-choose"] = "淑慎：你可以令一名其他角色摸一张牌",
}

-- when any character is about to take damage: lose 1 hp, prevent it, both draw
tj114__shushen:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj114__shushen.name) and not target.dead and data.damage > 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = tj114__shushen.name,
      prompt = "#tj114__shushen-invoke::" .. target.id .. ":" .. data.damage,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    room:loseHp(player, 1, tj114__shushen.name)
    if not player.dead then
      player:drawCards(1, tj114__shushen.name)
    end
    if target ~= player and not target.dead then
      target:drawCards(1, tj114__shushen.name)
    end
  end,
})

-- after you recover each 1 hp: another character draws one card
tj114__shushen:addEffect(fk.HpRecover, {
  anim_type = "support",
  trigger_times = function(self, event, target, player, data)
    return data.num
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj114__shushen.name) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj114__shushen-choose",
      skill_name = tj114__shushen.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    if not to.dead then
      to:drawCards(1, tj114__shushen.name)
    end
  end,
})

-- AI：只替友方挡伤害。自己受伤时总是发动（同样掉 1 点体力，还多摸一张、不触发对方的伤害类技能）；
--     替队友挡要自己体力 ≥2，且伤害 ≥2、或队友会因此濒死、或自己比其多至少 2 点体力。
tj114__shushen:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local parts = ai.data[2]:split(":")  -- "#tj114__shushen-invoke::<id>:<damage>"
    local to = ai.room:getPlayerById(tonumber(parts[3]))
    local n = tonumber(parts[4]) or 1
    local me = ai.player
    if not to then return false end
    if to == me then return true end
    if not ai:isFriend(to) or me.hp < 2 then return false end
    return n >= 2 or to.hp <= n or me.hp >= to.hp + 2
  end,
})

-- 回复后令一名其他角色摸牌：手牌最少的队友
tj114__shushen:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj114__shushen
