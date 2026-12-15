-- General: tj103__hezhaoyun (合赵云)  Skill: tj103__longlin (龙临)
-- adapted from ol/pkg/jsrg/skills/longlin.lua (GPL-3.0)
local longlin = fk.CreateSkill {
  name = "tj103__longlin",
}

Fk:loadTranslationTable{
  ["tj103__longlin"] = "龙临",
  [":tj103__longlin"] = "当其他角色于其出牌阶段内首次使用【杀】指定目标后，你可以弃置一张牌令此【杀】无效，然后其可以视为对你使用一张【决斗】，当你以此法造成伤害后，其本阶段不能再使用手牌。",

  ["#tj103__longlin-invoke"] = "龙临：弃置一张牌，令 %dest 使用的%arg无效，然后其可以视为对你使用【决斗】 ",
  ["#tj103__longlin-duel"] = "龙临：是否视为对 %dest 使用【决斗】？",
  ["@@tj103__longlin-phase"] = "龙临",

}

longlin:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(longlin.name) and target ~= player and target.phase == Player.Play and
      data.card.trueName == "slash" and data.firstTarget and not player:isNude() then
      local use_events = player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        local use = e.data
        return use.card.trueName == "slash" and use.from == target
      end, Player.HistoryPhase)
      return #use_events == 1 and use_events[1].id == player.room.logic:getCurrentEvent().id
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = longlin.name,
      cancelable = true,
      prompt = "#tj103__longlin-invoke::"..target.id..":"..data.card:toLogString(),
      skip = true
    })
    if #card > 0 then
      event:setCostData(self, {tos = {target}, cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, longlin.name, player, player)
    data.use.nullifiedTargets = table.simpleClone(room.players)
    if player.dead or target.dead then return end
    if not target:isProhibited(player, Fk:cloneCard("duel")) and
      room:askToSkillInvoke(target, {
        skill_name = longlin.name,
        prompt = "#tj103__longlin-duel::"..player.id,
      }) then
      room:useVirtualCard("duel", nil, target, player, longlin.name, true)
    end
  end,
})

longlin:addEffect(fk.Damage, {
  can_refresh = function(self, event, target, player, data)
    if target == player and data.card and data.card.trueName == "duel" and
      table.contains(data.card.skillNames, longlin.name) and not data.to.dead then
      local e = player.room.logic:getCurrentEvent().parent
      while e do
        if e.event == GameEvent.SkillEffect then
          local dat = e.data
          if dat.skill.name == longlin.name and dat.who == player then
            return true
          end
        end
        e = e.parent
      end
    end
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(data.to, "@@tj103__longlin-phase", 1)
  end,
})

-- changed from the OL version: the duel victim cannot use hand cards for the rest of the phase
longlin:addEffect("prohibit", {
  prohibit_use = function (self, player, card)
    if player:getMark("@@tj103__longlin-phase") > 0 and card then
      local subcards = card:isVirtual() and card.subcards or { card.id }
      return #subcards > 0 and table.every(subcards, function (id)
        return table.contains(player:getCardIds("h"), id)
      end)
    end
  end,
})

-- AI. Cancel an enemy's first slash aimed at me or a friend with my cheapest card (never a peach); the
-- slasher may duel me back, so only when I am not about to die from it.
longlin:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local from = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    if not (from and ai:isEnemy(from)) or ai.player.hp <= 1 then return {}, 0 end
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local tos = use and use.data.tos or {}
    if not table.find(tos, function(p) return ai:isFriend(p) end) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
-- the slasher: duel back only if I hold at least as many slashes as I expect the duelist to have
longlin:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    if not (to and ai:isEnemy(to)) then return false end
    local mine = #table.filter(ai.player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "slash" end)
    return mine >= 1 and mine * 3 >= to:getHandcardNum()
  end,
})

return longlin
