-- General: 马腾 (tj287__mateng)
-- Skill: 铁骑 (tj287__tieqi)
-- adapted from standard_ex/pkg/general/skills/tieji.lua (GPL-3.0)
local tieji = fk.CreateSkill{
  name = "tj287__tieqi",
}

Fk:loadTranslationTable{
  ["tj287__tieqi"] = "铁骑",
  [":tj287__tieqi"] = "当你使用【杀】指定目标后，你可以令其本回合非锁定技失效，然后你进行判定，若为红色，该角色不能使用【闪】；黑色，你摸两张牌。",

  ["@@tj287__tieqi-turn"] = "铁骑",
  ["#tj287__tieqi-invoke"] = "铁骑：是否对 %dest 发动“铁骑”，令其本回合非锁定技失效？",
}

tieji:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tieji.name) and
      data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tieji.name,
      prompt = "#tj287__tieqi-invoke::"..data.to.id,
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(data.to, "@@tj287__tieqi-turn")
    room:addPlayerMark(data.to, MarkEnum.UncompulsoryInvalidity .. "-turn")
    local judge = {
      who = player,
      reason = tieji.name,
      pattern = ".|.|heart,diamond",
    }
    room:judge(judge)
    if not judge.card then return end
    if judge.card.color == Card.Red then
      -- the target cannot use Jink against this Slash
      data:setDisresponsive(data.to)
    elseif judge.card.color == Card.Black and not player.dead then
      player:drawCards(2, tieji.name)
    end
  end,
})

-- AI：【杀】的目标是敌人就发动。
tieji:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return tieji
