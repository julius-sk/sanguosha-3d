-- General: 谋秦宓 (tj157__mouqinmi) / Skill: 专对
-- adapted from yj/pkg/yj2017/skills/zhuandui.lua
local zhuandui = fk.CreateSkill {
  name = "tj157__zhuandui"
}

Fk:loadTranslationTable{
  ["tj157__zhuandui"] = "专对",
  [":tj157__zhuandui"] = "当你使用【杀】指定目标后，你可以与其拼点：若你赢，其不能响应此【杀】。当你成为【杀】的目标后，你可以与其拼点：若你赢，此【杀】对你无效。",

  ["tj157__zhuandui1-invoke"] = "专对：你可以与 %dest 点，若赢，其不能响应此%arg",
  ["tj157__zhuandui2-invoke"] = "专对：你可以与 %dest 拼点，若赢，此%arg对你无效",

}

zhuandui:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuandui.name) and data.card.trueName == "slash" and
      not data.to.dead and player:canPindian(data.to)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = zhuandui.name,
      prompt = "tj157__zhuandui1-invoke::"..data.to.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local pindian = player:pindian({data.to}, zhuandui.name)
    if pindian.results[data.to].winner == player then
      data:setDisresponsive(data.to)
    end
  end,
})

zhuandui:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zhuandui.name) and data.card.trueName == "slash" and
      not data.from.dead and player:canPindian(data.from)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = zhuandui.name,
      prompt = "tj157__zhuandui2-invoke::"..data.from.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, {tos = {data.from}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local pindian = player:pindian({data.from}, zhuandui.name)
    if pindian.results[data.from].winner == player then
      data:setNullified(player)
    end
  end,
})

-- AI: pindian enemies only (天辩 lets me use the deck top instead of a hand card, so it is cheap).
-- Prompt "...::<other>:<card>": the other side is the slash target (offence) or its user (defence).
zhuandui:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber(((ai.data[2] or ""):split(":"))[3] or "")
    local to = id and ai.room:getPlayerById(id)
    return to and ai:isEnemy(to) or false
  end,
})

return zhuandui
