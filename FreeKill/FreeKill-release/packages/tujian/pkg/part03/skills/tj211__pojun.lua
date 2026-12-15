-- General: tj211__jiexusheng (界徐盛)  Skill: 破军
-- adapted from tenyear/pkg/tenyear_ex/skills/pojun.lua

local pojun = fk.CreateSkill {
  name = "tj211__pojun",
}

Fk:loadTranslationTable{
  ["tj211__pojun"] = "破军",
  [":tj211__pojun"] = "当你使用【杀】指定一个目标后，你可以将其至多X张牌扣置于该角色的武将牌旁（X为其体力上限），若其中有：装备牌，你弃置其中一张牌；锦囊牌，你摸两张牌；基本牌，此杀伤害+1。当前回合结束后，该角色获得这些牌。",

  ["#tj211__pojun-invoke"] = "破军：你可以扣置 %dest 至多%arg张牌",
  ["$tj211__pojun"] = "破军",
  ["#tj211__pojun-discard"] = "破军：弃置其中一张牌",
}

pojun:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(pojun.name) and data.card.trueName == "slash" and
      not data.to.dead and data.to.maxHp > 0 and not data.to:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = pojun.name,
      prompt = "#tj211__pojun-invoke::" .. data.to.id .. ":" .. data.to.maxHp,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToChooseCards(player, {
      skill_name = pojun.name,
      target = data.to,
      flag = "he",
      min = 1,
      max = data.to.maxHp,
    })
    if #cards == 0 then return end
    local has_equip = table.find(cards, function(id)
      return Fk:getCardById(id).type == Card.TypeEquip
    end) ~= nil
    local has_trick = table.find(cards, function(id)
      return Fk:getCardById(id).type == Card.TypeTrick
    end) ~= nil
    local has_basic = table.find(cards, function(id)
      return Fk:getCardById(id).type == Card.TypeBasic
    end) ~= nil
    data.to:addToPile("$tj211__pojun", cards, false, pojun.name, player)
    if has_equip and not player.dead and not data.to.dead then
      local ids = table.filter(cards, function(id)
        return table.contains(data.to:getPile("$tj211__pojun"), id)
      end)
      if #ids > 0 then
        local card = room:askToChooseCard(player, {
          target = data.to,
          flag = { card_data = { { pojun.name, ids } } },
          skill_name = pojun.name,
          prompt = "#tj211__pojun-discard",
        })
        if card then
          room:throwCard(card, pojun.name, data.to, player)
        end
      end
    end
    if has_trick and not player.dead then
      player:drawCards(2, pojun.name)
    end
    if has_basic then
      data.additionalDamage = (data.additionalDamage or 0) + 1
    end
  end,
})

pojun:addEffect(fk.TurnEnd, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and #player:getPile("$tj211__pojun") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(player:getPile("$tj211__pojun"), Player.Hand, player, fk.ReasonJustMove, pojun.name)
  end,
})

-- AI：【杀】的目标是敌人才发动（扣哪些牌由引擎默认决定，没有可挂的策略）。
pojun:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local id = tonumber((ai.data[2] or ""):split(":")[3] or "")
    local to = id and ai.room:getPlayerById(id)
    return to and ai:isEnemy(to) or false
  end,
})

return pojun
