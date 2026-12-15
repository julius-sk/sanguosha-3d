-- General: tj146__guansuo (关索)  Skill: tj146__zhiman (制蛮)
-- adapted from tenyear/pkg/tenyear_ex/skills/zhiman.lua (GPL-3.0)
local zhiman = fk.CreateSkill {
  name = "tj146__zhiman",
}

Fk:loadTranslationTable{
  ["tj146__zhiman"] = "制蛮",
  [":tj146__zhiman"] = "当你对其他角色造成伤害时，可防止此伤害，然后获得其区域内1张牌。",

  ["#tj146__zhiman-invoke"] = "制蛮：你可以防止对 %dest 造成的伤害，获得其区域内一张牌",

}

zhiman:addEffect(fk.DetermineDamageCaused, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhiman.name) and data.to ~= player
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = zhiman.name,
      prompt = "#tj146__zhiman-invoke::"..data.to.id,
    }) then
      event:setCostData(self, {tos = {data.to}})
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

-- AI: spare a friend (and take a card, e.g. a delayed trick from its judge area); enemies take the damage
zhiman:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    return to ~= nil and ai:isFriend(to)
  end,
})

return zhiman
