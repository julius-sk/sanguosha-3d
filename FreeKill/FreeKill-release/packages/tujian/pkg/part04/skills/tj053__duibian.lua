-- General: 蒋干 (tj053__jianggan) / Skill: 對辩
-- adapted from sxrm/pkg/suspicion/skills/duibian.lua (GPL-3.0)：改为每轮限一次、不限每回合首次受伤。
local duibian = fk.CreateSkill {
  name = "tj053__duibian",
}

Fk:loadTranslationTable{
  ["tj053__duibian"] = "對辩",
  [":tj053__duibian"] = "每轮限一次，当你受到伤害时，你可以与伤害来源延迟拼点并防止此伤害，然后其可以令你弃置其一张牌并公开结果：若其赢，你失去 1 点体力。",

  ["#tj053__duibian-invoke"] = "對辩：与 %dest 延时拼点并防止你受到的伤害，其可以令你弃置其一张牌公开结果，若其赢则你失去体力",
  ["#tj053__duibian-show"] = "對辩：是否令 %src 弃置你一张牌并公开拼点结果？若你赢则其失去体力",
  ["#tj053__duibian-discard"] = "對辩：弃置 %dest 一张牌",
}

local U = require "packages.utility.utility"

duibian:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(duibian.name) and
      player:usedSkillTimes(duibian.name, Player.HistoryRound) == 0 and
      data.from and data.from ~= player and player:canPindian(data.from)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = duibian.name,
      prompt = "#tj053__duibian-invoke::" .. data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    local to = data.from
    local pindian = U.delayedPindian(player, { to }, duibian.name)
    local function later()
      local turn = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
      if turn then
        turn:addCleaner(function() U.delayedPindianCleaner(pindian) end)
      else
        U.delayedPindianCleaner(pindian)
      end
    end
    if player.dead or to == nil or to.dead or to:isNude() then
      later()
      return
    end
    if room:askToSkillInvoke(to, {
      skill_name = duibian.name,
      prompt = "#tj053__duibian-show:" .. player.id,
    }) then
      local card = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = duibian.name,
        prompt = "#tj053__duibian-discard::" .. to.id,
      })
      room:throwCard(card, duibian.name, to, player)
      pindian = U.delayedPindianDisplay(pindian)
      U.delayedPindianCleaner(pindian)
      if pindian.results[to].winner == to and not player.dead then
        room:loseHp(player, 1, duibian.name)
      end
    else
      later()
    end
  end,
})

-- AI：受伤时总是发动（先防止伤害，之后最多失去 1 点体力）；作为伤害来源被问是否公开时，对方是敌人且自己牌≥2 才公开
duibian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    if prompt:startsWith("#tj053__duibian-show") then
      local parts = prompt:split(":")
      local from = parts[2] and ai.room:getPlayerById(tonumber(parts[2]))
      return from ~= nil and ai:isEnemy(from) and #ai.player:getCardIds("he") >= 2
    end
    return true
  end,
})

return duibian
