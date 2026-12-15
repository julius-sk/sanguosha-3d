-- General: 界李典 (tj020__jielidian)
-- Skill: 忘隙 (tj020__wangxi)
-- adapted from ol/pkg/ol_ex/skills/wangxi.lua

local wangxi = fk.CreateSkill {
  name = "tj020__wangxi",
}

Fk:loadTranslationTable{
  ["tj020__wangxi"] = "忘隙",
  [":tj020__wangxi"] = "当你对其他角色造成1点伤害后，或当你受到其他角色造成的1点伤害后，你可以摸两张牌并交给其一张牌，然后其本回合下次使用牌指定你为目标时，你可令该牌对你无效。",

  ["#tj020__wangxi-invoke"] = "忘隙：是否对 %dest 发动“忘隙”，摸两张牌并交给其一张牌",
  ["#tj020__wangxi-give"] = "忘隙：将一张牌交给 %dest",
  ["#tj020__wangxi-nullify"] = "忘隙：是否令 %dest 使用的%arg对你无效？",
  ["@@tj020__wangxi-turn"] = "忘隙",
}

local spec = {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wangxi.name) and
      data.from and data.from ~= data.to and not (data.from.dead or data.to.dead)
  end,
  on_cost = function(self, event, target, player, data)
    local to = data.from == player and data.to or data.from
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = wangxi.name,
      prompt = "#tj020__wangxi-invoke::"..to.id,
    }) then
      event:setCostData(self, { tos = { to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    player:drawCards(2, wangxi.name)
    if player.dead or to.dead then return end
    if not player:isNude() then
      local card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = wangxi.name,
        prompt = "#tj020__wangxi-give::"..to.id,
        cancelable = false,
      })
      if #card > 0 then
        room:moveCardTo(card, Card.PlayerHand, to, fk.ReasonGive, wangxi.name, nil, false, player)
      end
    end
    if player.dead or to.dead then return end
    room:addTableMarkIfNeed(to, "@@tj020__wangxi-turn", player.id)
  end,
}

wangxi:addEffect(fk.Damage, spec)
wangxi:addEffect(fk.Damaged, spec)

wangxi:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.from ~= player and
      table.contains(data.from:getTableMark("@@tj020__wangxi-turn"), player.id)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    -- only the next use counts, whether or not the card is nullified
    room:removeTableMark(data.from, "@@tj020__wangxi-turn", player.id)
    if room:askToSkillInvoke(player, {
      skill_name = wangxi.name,
      prompt = "#tj020__wangxi-nullify::"..data.from.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data.use.nullifiedTargets = data.use.nullifiedTargets or {}
    table.insertIfNeed(data.use.nullifiedTargets, player)
  end,
})

-- 摸二给一总是净赚一张；“无效”只在牌对自己有害时用（伤害牌，或非友方使用的牌）
wangxi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2] or ""
    if not prompt:startsWith("#tj020__wangxi-nullify") then return true end
    local from = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = use and use.data.card
    if card and card.is_damage_card then return true end
    return not (from and ai:isFriend(from))
  end,
})
-- 交出的牌：挑最不值钱的
wangxi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 0
  end,
})

return wangxi
