-- General: 曹冲 (tj029__caochong) / Skill: 仁心 (tj029__renxin)
-- adapted from yj/pkg/yj2013/skills/nos__renxin.lua (FreeKill community package, GPL-3.0)
local renxin = fk.CreateSkill {
  name = "tj029__renxin",
}

Fk:loadTranslationTable{
  ["tj029__renxin"] = "仁心",
  [":tj029__renxin"] = "当一名其他角色处于濒死状态时，你可以翻面并将所有手牌交给该角色，令其回复一点体力。",

  ["#tj029__renxin-invoke"] = "仁心：你可以翻面并将所有手牌交给 %dest，令其回复1点体力",

}

renxin:addEffect(fk.AskForPeaches, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(renxin.name) and
      not player:isKongcheng() and data.who ~= player
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = renxin.name,
      prompt = "#tj029__renxin-invoke::"..data.who.id,
    }) then
      event:setCostData(self, {tos = {data.who}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:turnOver()
    if player:isKongcheng() or player.dead or data.who.dead then return end
    room:moveCardTo(player:getCardIds("h"), Card.PlayerHand, data.who, fk.ReasonGive, renxin.name, nil, false, player)
    if not data.who.dead then
      room:recover{
        who = data.who,
        num = 1,
        recoverBy = player,
        skillName = renxin.name,
      }
    end
  end,
})

renxin:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local target = ai.room:getPlayerById(tonumber(string.split(ai.data[2], ":")[3]))
    return ai:getBenefitOfEvents(function(logic)
      logic:turnOver(ai.player)
      logic:moveCardTo(ai.player:getCardIds("h"), Card.PlayerHand, target, fk.ReasonGive, renxin.name)
      logic:recover{
        who = target,
        num = 1,
        recoverBy = ai.player,
      }
    end) >= 0
  end,
})

return renxin
