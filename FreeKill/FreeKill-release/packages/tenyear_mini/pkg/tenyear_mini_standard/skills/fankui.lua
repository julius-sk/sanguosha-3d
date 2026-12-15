
local fankui = fk.CreateSkill{
  name = "ty_m__fankui",
}

Fk:loadTranslationTable{
  ["ty_m__fankui"] = "反馈",
  [":ty_m__fankui"] = "当你受到1点伤害后，你可以获得伤害来源的一张牌并摸一张牌。",

  ["#ty_m__fankui-invoke"] = "反馈：你可以获得 %dest 一张牌并摸一张牌",

  ["$ty_m__fankui1"] = "哼，自作孽不可活！",
  ["$ty_m__fankui2"] = "哼，正中下怀！",
}

fankui:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fankui.name) and
      data.from and not data.from.dead and not data.from:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = fankui.name,
      prompt = "#ty_m__fankui-invoke::"..data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.from ~= player or #player:getCardIds("e") > 0 then
      local card = room:askToChooseCard(player, {
        target = data.from,
        flag = data.from == player and "e" or "he",
        skill_name = fankui.name,
      })
      room:obtainCard(player, card, false, fk.ReasonPrey, player, fankui.name)
      if player.dead then return end
    end
    player:drawCards(1, fankui.name)
  end
})

fankui:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    local data = ai.room.logic:getCurrentEvent().data._data
    local player = ai.player
    local ret, benefit = player.ai:askToChooseCards({
      cards = data.from:getCardIds("he"),
      skill_name = self.skill_name,
      data = {
        toArea = Card.PlayerHand,
        target = player,
        reason = fk.ReasonPrey,
        proposer = player,
      },
    })
    return ai:getBenefitOfEvents(function(logic)
      logic:obtainCard(player, ret, false, fk.ReasonPrey, player, self.skill_name)
      logic:drawCards(player, 1)
    end) >= 0
  end,
})

return fankui
