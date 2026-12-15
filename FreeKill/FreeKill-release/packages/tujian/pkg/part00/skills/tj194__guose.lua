-- General: 谋大乔 (tj194__moudaqiao)
-- Skill: 国色 (tj194__guose)
-- adapted from standard_ex/pkg/general/skills/guose.lua (GPL-3.0)
Fk:loadTranslationTable{
  ["tj194__guose"] = "国色",
  [":tj194__guose"] = "出牌阶段限四次，你可以选择一项：1.将一张方块♦牌当【乐不思蜀】使用；2.弃置场上的一张【乐不思蜀】。若如此做，你摸一张牌。你对判定区存在【乐不思蜀】的角色使用牌时额外结算一次。",

  ["#tj194__guose_use"] = "国色：将一张<font color='red'>♦</font>牌当【乐不思蜀】使用，然后你摸一张牌",
  ["#tj194__guose_throw"] = "国色：弃置场上一张【乐不思蜀】，然后你摸一张牌",
  ["tj194__guose_use"] = "使用乐不思蜀",
  ["tj194__guose_throw"] = "弃置乐不思蜀",
}

local guose = fk.CreateSkill{
  name = "tj194__guose",
}

guose:addEffect("active", {
  anim_type = "control",
  card_num = function (self)
    return self.interaction.data == "tj194__guose_use" and 1 or 0
  end,
  target_num = 1,
  prompt = function (self)
    return "#"..self.interaction.data
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(guose.name, Player.HistoryPhase) < 4
  end,
  interaction = UI.ComboBox {choices = {"tj194__guose_use" , "tj194__guose_throw"}},
  card_filter = function(self, player, to_select, selected)
    if #selected > 0 or self.interaction.data ~= "tj194__guose_use" or
      Fk:getCardById(to_select).suit ~= Card.Diamond then return false end
    local card = Fk:cloneCard("indulgence")
    card:addSubcard(to_select)
    return player:canUse(card) and not player:prohibitUse(card)
  end,
  target_filter = function(self, player, to_select, selected, cards)
    if #selected > 0 or not self.interaction.data then return false end
    if self.interaction.data == "tj194__guose_use" then
      if #cards ~= 1 then return false end
      local card = Fk:cloneCard("indulgence")
      card:addSubcard(cards[1])
      return to_select ~= player and not player:isProhibited(to_select, card)
    else
      return to_select:hasDelayedTrick("indulgence")
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    if self.interaction.data == "tj194__guose_use" then
      room:useVirtualCard("indulgence", effect.cards, player, target, guose.name)
    else
      local ids = {}
      for _, id in ipairs(target:getCardIds("j")) do
        local card = target:getVirtualEquip(id) or Fk:getCardById(id)
        if card.name == "indulgence" then
          table.insert(ids, id)
        end
      end
      if #ids > 0 then
        local id = ids[1]
        if #ids > 1 and not player.dead then
          id = room:askToChooseCard(player, {
            target = target,
            flag = { card_data = {{ guose.name, ids }} },
            skill_name = guose.name,
          })
        end
        room:throwCard(id, guose.name, target, player)
      end
    end
    if not player.dead then
      player:drawCards(1, guose.name)
    end
  end,
})

-- cards you use take effect one extra time on targets who have Indulgence in their judge area
guose:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(guose.name) and not data.to.dead and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      data.to:hasDelayedTrick("indulgence")
  end,
  on_cost = function(self, event, target, player, data)
    event:setCostData(self, { tos = { data.to } })
    return true
  end,
  on_use = function(self, event, target, player, data)
    data.use:changeEffectTimes(data.to, 1)
  end,
})

-- AI：先弃队友判定区的【乐不思蜀】；否则用最不值钱的♦牌对敌人（手牌多的优先）使用【乐不思蜀】（不用【桃】）。
guose:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 6,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    for _, p in ipairs(ai.room.alive_players) do
      if ai:isFriend(p) and p:hasDelayedTrick("indulgence") then
        return { {}, { p }, "tj194__guose_throw" }, 150
      end
    end
    ai.handler:update("Interaction", "1", "update", "tj194__guose_use")
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return end
    ai:sortCards(cards, "keep_value")
    ai:selectCard(cards[1], true)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    ai:selectCard(cards[1], false)
    if best then return { { cards[1] }, { best }, "tj194__guose_use" }, 100 end
  end,
})

return guose
