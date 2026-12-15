-- General: 孙茹 (tj239__sunru) / Skill: 撷翠
-- adapted from tenyear/pkg/tenyear_huicui/skills/xiecui.lua
local xiecui = fk.CreateSkill {
  name = "tj239__xiecui",
}

Fk:loadTranslationTable{
  ["tj239__xiecui"] = "撷翠",
  [":tj239__xiecui"] = "每回合限一次，有角色使用牌造成伤害时，你可以令此伤害+1。若该角色手牌数大于等于体力值，其获得此牌且其本回合的手牌上限+1。",

  ["#tj239__xiecui-invoke"] = "撷翠：你可以令 %src 对 %dest造成的伤害+1",

}

xiecui:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xiecui.name) and target and not target.dead and data.card and
      player:usedSkillTimes(xiecui.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = xiecui.name,
      prompt = "#tj239__xiecui-invoke:"..target.id..":"..data.to.id
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:changeDamage(1)
    if not target.dead and target:getHandcardNum() >= target.hp then
      room:addPlayerMark(target, MarkEnum.AddMaxCardsInTurn, 1)
      if room:getCardArea(data.card) == Card.Processing then
        room:moveCardTo(data.card, Card.PlayerHand, target, fk.ReasonJustMove, xiecui.name)
      end
    end
  end,
})

-- AI: +1 damage whenever the victim is an enemy (prompt "#...:source:victim").
xiecui:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber(((ai.data[2] or ""):split(":"))[3] or "")
    local to = id and ai.room:getPlayerById(id)
    return to and ai:isEnemy(to) or false
  end,
})

return xiecui
