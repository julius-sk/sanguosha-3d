-- General: 谋蔡夫人 (tj302__moucaifuren)
-- Skill: 献州 (tj302__xianzhou)
-- adapted from tenyear/pkg/tenyear_ex/skills/xianzhou.lua

local xianzhou = fk.CreateSkill {
  name = "tj302__xianzhou",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj302__xianzhou"] = "献州",
  [":tj302__xianzhou"] = "限定技，出牌阶段或当你进入濒死时，你可以将装备区里的所有牌交给一名其他角色，然后你复原武将牌并回复X点体力，且对其攻击范围内的至多X名角色各造成1点伤害（X为你以此法交给其的牌数）。",

  ["#tj302__xianzhou"] = "献州：将所有装备交给一名角色，你复原武将牌、回复体力并对其攻击范围内的角色造成伤害",
  ["#tj302__xianzhou-invoke"] = "献州：你可以将装备区里的所有牌交给一名其他角色，复原武将牌并回复等量体力",
  ["#tj302__xianzhou-choose"] = "献州：对 %dest 攻击范围内至多%arg名角色各造成1点伤害",
}

---@param room Room
---@param player ServerPlayer
---@param target ServerPlayer
local function doXianzhou(room, player, target)
  local n = #player:getCardIds("e")
  room:obtainCard(target, player:getCardIds("e"), false, fk.ReasonGive, player, xianzhou.name)
  if player.dead then return end
  player:reset()
  if player.dead then return end
  if player:isWounded() then
    room:recover{
      who = player,
      num = math.min(n, player:getLostHp()),
      recoverBy = player,
      skillName = xianzhou.name,
    }
  end
  if player.dead or target.dead then return end
  local targets = table.filter(room.alive_players, function(p)
    return target:inMyAttackRange(p)
  end)
  if #targets > 0 then
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = n,
      prompt = "#tj302__xianzhou-choose::"..target.id..":"..n,
      skill_name = xianzhou.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      for _, p in ipairs(tos) do
        if not p.dead then
          room:damage{
            from = player,
            to = p,
            damage = 1,
            skillName = xianzhou.name,
          }
        end
      end
    end
  end
end

xianzhou:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj302__xianzhou",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(xianzhou.name, Player.HistoryGame) == 0 and #player:getCardIds("e") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    doXianzhou(room, effect.from, effect.tos[1])
  end,
})

xianzhou:addEffect(fk.EnterDying, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xianzhou.name) and
      player:usedSkillTimes(xianzhou.name, Player.HistoryGame) == 0 and #player:getCardIds("e") > 0 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#tj302__xianzhou-invoke",
      skill_name = xianzhou.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    doXianzhou(player.room, player, event:getCostData(self).tos[1])
  end,
})

-- 交给谁：优先攻击范围内敌人最多的友方；没有友方时（濒死自救）才交给敌方
local function xianzhouReceiver(ai, candidates)
  local best, best_n
  for _, p in ipairs(candidates) do
    local n = #table.filter(ai.room.alive_players, function(q) return ai:isEnemy(q) and p:inMyAttackRange(q) end)
    if ai:isFriend(p) then n = n + 100 end
    if not best or n > best_n then best, best_n = p, n end
  end
  return best, best_n or 0
end

-- 濒死时一定发动（自救）；造成伤害时只打敌人
xianzhou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    if (ai.data[2] or ""):startsWith("#tj302__xianzhou-invoke") then
      local to = xianzhouReceiver(ai, ai:getEnabledTargets())
      return to and { to } or {}, 1
    end
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      cancelable = true, max_num = ai.data[4].num,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
      end,
    }
  end,
})
-- 限定技，出牌阶段只在“交给友方、回复至少2点、能打到不少于X名敌人”时用，否则留着濒死自救
xianzhou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local x = #player:getCardIds("e")
    if x < 2 or player:getLostHp() < 2 then return nil end
    local to, n = xianzhouReceiver(ai, ai:getEnabledTargets())
    if not to or not ai:isFriend(to) or n - 100 < math.min(x, 2) then return nil end
    return { {}, { to } }, 300
  end,
})

return xianzhou
