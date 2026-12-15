-- General: tj351__wangyue (王越)  Skill: tj351__shifeng (试锋)
-- adapted from tenyear/tenyear_huicui/skills/shifeng.lua
local shifeng = fk.CreateSkill {
  name = "tj351__shifeng",
}

Fk:loadTranslationTable{
  ["tj351__shifeng"] = "试锋",
  [":tj351__shifeng"] = "每回合每项限一次：1.其他角色使用目标包括你的伤害牌结算后，你可视为对其使用一张【决斗】；2.其他角色使用 【决斗】指定目标后，若目标不为你，你可获得此牌并将目标更改为你。",

  ["#tj351__shifeng-invoke1"] = "试锋：是否视为对 %dest 使用【决斗】？",
  ["#tj351__shifeng-invoke2"] = "试锋：是否将 %src 使用的%arg的目标转移给你？",

}

shifeng:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  max_turn_use_time = 1,
  can_trigger = function(self, event, target, player, data)
    if data.card.is_damage_card and table.contains(data.tos, player) and data.from ~= player and not data.from.dead and
      player:hasSkill(shifeng.name) and self:withinTimesLimit(player) then
      local duel = Fk:cloneCard("duel")
      duel.skillName = shifeng.name
      return player:canUseTo(duel, data.from)
    end
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = shifeng.name,
      prompt = "#tj351__shifeng-invoke1::"..data.from.id
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local duel = Fk:cloneCard("duel")
    duel.skillName = shifeng.name
    player.room:useCard {
      from = player,
      tos = event:getCostData(self).tos,
      card = duel,
    }
  end,
})

--线上实测是在指定第一个目标后发动，取消其他目标并令data.to = player（会继承发动后的无双属性等）
--实现起来会有问题，故不采用
shifeng:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  max_turn_use_time = 1,
  can_trigger = function(self, event, target, player, data)
    return data.card.trueName == "duel" and data.firstTarget and
      data.from ~= player and not table.contains(data.use.tos, player) and
      player:hasSkill(shifeng.name) and self:withinTimesLimit(player) and
      not data.from:isProhibited(player, data.card)
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = shifeng.name,
      prompt = "#tj351__shifeng-invoke2:"..data.from.id.."::"..data.card:toLogString()
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if room:getCardArea(data.card) == Card.Processing then
      room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, shifeng.name)
    end
    data:cancelAllTarget()
    data:addTarget(player)
  end,
})

-- 1. 反击决斗：只对敌人，且模拟收益为正；2. 转移决斗：敌人决斗友方时替友方接下（自己体力≥2或手里有杀）
shifeng:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local room, player, prompt = ai.room, ai.player, ai.data[2] or ""
    local parts = prompt:split(":")
    if prompt:startsWith("#tj351__shifeng-invoke1") then
      local to = room:getPlayerById(tonumber(parts[3]))
      if not to or not ai:isEnemy(to) then return false end
      local duel = Fk:cloneCard("duel")
      duel.skillName = self.skill_name
      return ai:getBenefitOfEvents(function(logic)
        logic:useCard { from = player, tos = { to }, card = duel }
      end) > 0
    end
    local from = room:getPlayerById(tonumber(parts[2]))
    local e = room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not from or not e or not ai:isEnemy(from) then return false end
    local has_slash = table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    return table.find(e.data.tos, function(p) return p ~= player and ai:isFriend(p) end) ~= nil and
      (player.hp >= 2 or has_slash ~= nil)
  end,
})

return shifeng
