-- General: tj180__zhugejun (诸葛均)  Skill: 孤脉
-- adapted from tenyear/pkg/tenyear_huicui/skills/gumai.lua

local tj180__gumai = fk.CreateSkill {
  name = "tj180__gumai",
}

Fk:loadTranslationTable{
  ["tj180__gumai"] = "孤脉",
  [":tj180__gumai"] = "每轮限一次，当你造成/受到伤害时，你可以展示所有手牌，令此伤害+1/-1。若展示的牌花色相同，你可以弃置一张手牌令此技能视为未发动过。",

  ["#tj180__gumai-plus"] = "孤脉：你可以展示手牌，令 %dest 受到的%arg点%arg2伤害+1",
  ["#tj180__gumai-minus"] = "孤脉：你可以展示手牌，令 %dest 受到的%arg点%arg2伤害-1",

  ["#tj180__gumai-discard"] = "孤脉：是否弃置一张手牌令此技能视为未发动？",
}

local spec = { ---@type TrigSkelSpec<fun(self: TriggerSkill, event: DamageEvent, target: ServerPlayer, player: ServerPlayer, data: DamageData):any>
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj180__gumai.name) and not player:isKongcheng() and
      player:usedSkillTimes(tj180__gumai.name, Player.HistoryRound) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local plus = event == fk.DamageCaused
    local invoke = player.room:askToSkillInvoke(player, {
      skill_name = tj180__gumai.name,
      prompt = (plus and "#tj180__gumai-plus::" or "#tj180__gumai-minus::") .. data.to.id .. ":" .. data.damage .. ":" .. Fk:getDamageNatureName(data.damageType),
    })
    if invoke then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data:changeDamage(event == fk.DamageCaused and 1 or -1)
    local cards = table.simpleClone(player:getCardIds("h"))
    local first_card = Fk:getCardById(cards[1])
    local yes = table.every(cards, function (id)
      return Fk:getCardById(id):compareSuitWith(first_card)
    end)
    player:showCards(cards)
    if player.dead then return end
    if yes and
      #room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = tj180__gumai.name,
      cancelable = true,
      prompt = "#tj180__gumai-discard",
    }) == 1 then
      player:setSkillUseHistory(tj180__gumai.name, 0, Player.HistoryRound)
    end
  end,
}

tj180__gumai:addEffect(fk.DamageCaused, spec)
tj180__gumai:addEffect(fk.DamageInflicted, spec)

-- 加伤只对敌人；减伤总是发动
tj180__gumai:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    if parts[1] == "#tj180__gumai-minus" then return true end
    local to = ai.room:getPlayerById(tonumber(parts[3] or ""))
    return to ~= nil and ai:isEnemy(to)
  end,
})
-- 手牌同花色时：弃最不值钱的一张重置
tj180__gumai:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj180__gumai
