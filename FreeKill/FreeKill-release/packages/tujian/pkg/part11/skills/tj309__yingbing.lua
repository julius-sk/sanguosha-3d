-- General: 军张宝 (tj309__junzhangbao) / Skill: 影兵 (tj309__yingbing)  -- original
local S = require "packages.tujian.pkg.summon_util"

local yingbing = fk.CreateSkill {
  name = "tj309__yingbing",
}

Fk:loadTranslationTable{
  ["tj309__yingbing"] = "影兵",
  [":tj309__yingbing"] = "召唤技，游戏开始时，你在场上随机召唤2个“影兵”单位，体力4，计入座次和距离计算，无回合且立刻弃置获得的牌，受到【杀】的伤害-1，死亡后则不计入座次和距离计算，性别男，势力与你相同。你死亡时其皆死亡。每轮限一次，你秘密选择一个“影兵”，每轮结束或当你进入濒死时，你可以展示你的选择目标，然后你与其交换体力值和座次。",
  ["#tj309__yingbing-choose"] = "影兵：你可以秘密选择一个“影兵”",
  ["#tj309__yingbing-swap"] = "影兵：你可以展示你秘密选择的 %dest，与其交换体力值和座次",
}

local UNIT = "tj309__yingbing_unit"

--- 召唤一个影兵；pos 为空则随机位置
function S.summonYingbing(player, pos)
  local room = player.room
  local unit = S.summon(player, UNIT, { after = pos or table.random(room.alive_players), hp = 4, maxHp = 4 })
  if not unit then S.fullLog(player) end
  return unit
end

S.summoners[yingbing.name] = function(player)
  local a = S.summonYingbing(player)
  local b = S.summonYingbing(player)
  return a or b
end

yingbing:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yingbing.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, yingbing.name)
  end,
})

-- 影兵受到【杀】的伤害-1
yingbing:addEffect(fk.DamageInflicted, {
  global = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and player.general == UNIT and data.card and data.card.trueName == "slash"
  end,
  on_refresh = function(self, event, target, player, data)
    data:changeDamage(-1)
  end,
})

yingbing:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yingbing.name) and #S.unitsOf(player, UNIT) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = S.unitsOf(player, UNIT),
      min_num = 1,
      max_num = 1,
      prompt = "#tj309__yingbing-choose",
      skill_name = yingbing.name,
      cancelable = true,
      no_indicate = true,
    })
    if #tos > 0 then
      event:setCostData(self, { to = tos[1] })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    -- 秘密选择：只记在服务器端的角色标记里，不带 @ 前缀，不会显示给任何人
    player.room:setPlayerMark(player, "tj309__yingbing_secret-round", event:getCostData(self).to.id)
  end,
})

local function secret(player)
  local id = player:getMark("tj309__yingbing_secret-round")
  if id == 0 then return nil end
  local p = player.room:getPlayerById(id)
  if p and not p.dead then return p end
end

local swap_spec = {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if event == fk.EnterDying and target ~= player then return false end
    return player:hasSkill(yingbing.name) and secret(player) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local to = secret(player)
    if player.room:askToSkillInvoke(player, {
      skill_name = yingbing.name,
      prompt = "#tj309__yingbing-swap::" .. to.id,
    }) then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:setPlayerMark(player, "tj309__yingbing_secret-round", 0)
    local a, b = player.hp, to.hp
    room:setPlayerProperty(player, "hp", math.min(b, player.maxHp))
    room:setPlayerProperty(to, "hp", math.min(math.max(a, 1), to.maxHp))
    S.swap(player, to, yingbing.name)
  end,
}

yingbing:addEffect(fk.RoundEnd, swap_spec)
yingbing:addEffect(fk.EnterDying, swap_spec)

-- AI：每轮秘密选体力最多的影兵；交换体力和座次时，只在该影兵体力比自己多时交换（濒死时几乎总是）。
yingbing:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if not best or p.hp > best.hp then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
yingbing:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]) or 0)
    return to ~= nil and to.hp > ai.player.hp
  end,
})

return yingbing
