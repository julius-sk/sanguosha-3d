-- General: 阮籍 (tj083__ruanji) / Skill: 酒遁 (tj083__jiudun)
-- adapted from tenyear/pkg/tenyear_huicui/skills/jiudun.lua (FreeKill community package, GPL-3.0)
local tj083__jiudun = fk.CreateSkill {
  name = "tj083__jiudun",
}

Fk:loadTranslationTable{
  ["tj083__jiudun"] = "酒遁",
  [":tj083__jiudun"] = "你使用的【酒】的加伤效果不会因回合结束而消失；当你成为其他角色使用黑色牌的目标后，若你不处于【酒】的加伤状态，则你可以摸一张牌并视为使用一张【酒】，否则你可以弃置一张牌令此牌对你无效。",

  ["@tj083__jiudun_drank"] = "酒",
  ["#tj083__jiudun-invoke"] = "酒遁：你可以摸一张牌，视为使用【酒】",
  ["#tj083__jiudun-card"] = "酒遁：你可以弃置一张牌，令%arg对你无效",

}

tj083__jiudun:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj083__jiudun.name) and
      data.card.color == Card.Black and data.from ~= player and
      (player.drank + player:getMark("@tj083__jiudun_drank") == 0 or not player:isNude())
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if player.drank + player:getMark("@tj083__jiudun_drank") == 0 then
      return room:askToSkillInvoke(player, {
        skill_name = tj083__jiudun.name,
        prompt = "#tj083__jiudun-invoke",
      })
    else
      local card = room:askToDiscard(player, {
        skill_name = tj083__jiudun.name,
        min_num = 1,
        max_num = 1,
        include_equip = true,
        prompt = "#tj083__jiudun-card:::"..data.card:toLogString(),
        cancelable = true,
        skip = true,
      })
      if #card > 0 then
        event:setCostData(self, {cards = card})
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player.drank + player:getMark("@tj083__jiudun_drank") == 0 then
      player:drawCards(1, tj083__jiudun.name)
      if player.dead then return end
      room:useVirtualCard("analeptic", nil, player, player, tj083__jiudun.name, true)
    else
      room:throwCard(event:getCostData(self).cards, tj083__jiudun.name, player, player)
      data:setNullified(player)
    end
  end,
})

tj083__jiudun:addEffect(fk.PreCardEffect, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(tj083__jiudun.name) and data.to == player and
      data.card.name == "analeptic" and
      not (data.extra_data and data.extra_data.analepticRecover)
  end,
  on_refresh = function(self, event, target, player, data)
    data:changeCardSkill("tj083__jiudun__analeptic_skill")
  end,
})

tj083__jiudun:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and player:getMark("@tj083__jiudun_drank") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalDamage = (data.additionalDamage or 0) + player:getMark("@tj083__jiudun_drank")
    data.extra_data = data.extra_data or {}
    data.extra_data.drankBuff = player:getMark("@tj083__jiudun_drank")
    player.room:setPlayerMark(player, "@tj083__jiudun_drank", 0)
  end,
})

-- AI：未饮酒时摸一张并视为喝酒（纯收益）；已饮酒时只在此牌有害时弃一张最不值钱的牌令其无效
local JIUDUN_HARMFUL = { "dismantlement", "snatch", "duel", "fire_attack", "savage_assault", "archery_attack",
  "indulgence", "supply_shortage", "iron_chain", "collateral" }
tj083__jiudun:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})
tj083__jiudun:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = e and e.data.card
    if not (card and (card.is_damage_card or table.contains(JIUDUN_HARMFUL, card.trueName))) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return Fk:getCardById(id).trueName ~= "peach"
    end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj083__jiudun
