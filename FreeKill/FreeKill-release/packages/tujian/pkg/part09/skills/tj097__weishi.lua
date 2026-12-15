-- General: 谋关羽 (tj097__mouguanyu) / Skill: 威势
-- adapted from tenyear/pkg/tenyear_mou/skills/weishi.lua
local weishi = fk.CreateSkill {
  name = "tj097__weishi",
}

Fk:loadTranslationTable {
  ["tj097__weishi"] = "威势",
  [":tj097__weishi"] = "每回合每项限一次，你成为其他角色非伤害牌目标后，可弃置半数手牌（向上取整），令此牌对你无效；你成为其他角色伤害牌目标结算后，你摸两张牌，并可对其使用一张【杀】。",

  ["#tj097__weishi-discard"] = "威势：你可以弃置%arg张手牌，令%arg2对你无效",
  ["#tj097__weishi-draw"] = "威势：是否摸两张牌并可以对 %dest 使用【杀】？",
  ["#tj097__weishi-slash"] = "威势：你可以对 %dest 使用【杀】",

}

weishi:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(weishi.name) and
        data.from ~= player and not data.card.is_damage_card and
        player:usedEffectTimes(self.name, Player.HistoryTurn) == 0 and
        not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local num = (player:getHandcardNum() + 1) // 2
    local cards = room:askToDiscard(player, {
      skill_name = weishi.name,
      min_num = num,
      max_num = num,
      include_equip = false,
      cancelable = true,
      prompt = "#tj097__weishi-discard:::" .. num .. ":" .. data.card:toLogString(),
      skip = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:throwCard(event:getCostData(self).cards, weishi.name, player, player)
    data:setNullified(player)
  end,
})

weishi:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(weishi.name) and table.contains(data.tos, player) and
        data.card.is_damage_card and player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(2, weishi.name)
    if player.dead or target.dead then return end
    local use = room:askToUseCard(player, {
      skill_name = weishi.name,
      pattern = "slash",
      prompt = "#tj097__weishi-slash::" .. target.id,
      cancelable = true,
      extra_data = {
        exclusive_targets = { target.id },
        bypass_distances = true,
        bypass_times = true,
      }
    })
    if use then
      use.extraUse = true
      room:useCard(use)
    end
  end,
})

-- AI：弃半数手牌令非伤害牌无效——只挡敌人的控制牌：乐不思蜀/兵粮寸断（弃牌数 <= 3），
-- 顺手牵羊/过河拆桥/借刀杀人等（弃牌数 <= 1）；队友的牌和其他牌不挡
local heavy = { indulgence = 3, supply_shortage = 3 }
local light = { snatch = 1, dismantlement = 1, collateral = 1, iron_chain = 0 }
weishi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local use = e and e.data
    if not (use and use.from and ai:isEnemy(use.from)) then return {}, 0 end
    local limit = heavy[use.card.trueName] or light[use.card.trueName] or 0
    if data.min_num > limit then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 1
  end,
})

return weishi
