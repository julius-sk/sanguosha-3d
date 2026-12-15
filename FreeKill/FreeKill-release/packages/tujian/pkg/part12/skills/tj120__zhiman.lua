-- General: 界马谡 (tj120__jiemasu) / Skill: 制蛮
-- 第一句 adapted from part01/skills/tj146__zhiman.lua ← tenyear/pkg/tenyear_ex/skills/zhiman.lua (GPL-3.0)，第二句 original
-- 判断（待用户确认）：第二句要求你有手牌才能发动（「弃置所有手牌」作为代价）；发动的心战不占心战每回合一次的次数。
local X = require "packages.tujian.pkg.part12.xinzhan_util"

local zhiman = fk.CreateSkill {
  name = "tj120__zhiman",
}

Fk:loadTranslationTable{
  ["tj120__zhiman"] = "制蛮",
  [":tj120__zhiman"] = "当你对其他角色造成伤害时，可防止此伤害，然后获得其区域内1张牌。当你成为【南蛮入侵】的目标时，你可以弃置所有手牌并发动一次“心战”。",

  ["#tj120__zhiman-invoke"] = "制蛮：你可以防止对 %dest 造成的伤害，获得其区域内一张牌",
  ["#tj120__zhiman-xinzhan"] = "制蛮：你可以弃置所有手牌，发动一次“心战”",
}

zhiman:addEffect(fk.DetermineDamageCaused, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhiman.name) and data.to ~= player
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
        skill_name = zhiman.name,
        prompt = "#tj120__zhiman-invoke::" .. data.to.id,
      }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:preventDamage()
    if not data.to:isAllNude() then
      local card = room:askToChooseCard(player, {
        target = data.to,
        flag = "hej",
        skill_name = zhiman.name,
      })
      room:obtainCard(player, card, false, fk.ReasonPrey, player, zhiman.name)
    end
  end,
})

zhiman:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhiman.name) and data.card.trueName == "savage_assault" and
      not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = zhiman.name, prompt = "#tj120__zhiman-xinzhan" })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(player:getCardIds("h"), function(id) return not player:prohibitDiscard(id) end)
    room:throwCard(ids, zhiman.name, player, player)
    if not player.dead then
      room:notifySkillInvoked(player, X.NAME, "drawcard")
      X.resolve(player)
    end
  end,
})

-- AI：①只对友方防止伤害并拿其一张牌；②只在手牌不多于 1 张且不是【杀】时弃光手牌发动心战
zhiman:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    if prompt:startsWith("#tj120__zhiman-invoke") then
      local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or -1)
      return to ~= nil and ai:isFriend(to)
    end
    local hand = ai.player:getCardIds("h")
    return #hand == 0 or (#hand == 1 and Fk:getCardById(hand[1]).trueName ~= "slash")
  end,
})

return zhiman
