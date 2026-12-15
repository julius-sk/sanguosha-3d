-- General: derived skill (granted by another skill of this part)  Skill: tj098__longyin ()
-- adapted from sxrm/pride/skills/longyin.lua
local longyin = fk.CreateSkill {
  name = "tj098__longyin",
}

Fk:loadTranslationTable{
  ["tj098__longyin"] = "龙吟",
  [":tj098__longyin"] = "当魔关羽于其出牌阶段使用【杀】时，你可以弃置一张牌令此【杀】不计入出牌阶段使用次数，若此【杀】为红色，你摸一张牌。",

  ["#tj098__longyin-invoke"] = "龙吟：你可以弃置一张牌令 %dest 的【杀】不计入次数限制",
}

longyin:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return
      player:getMark("tj098__weiwo_owner_" .. self.name) == target.id and
      player:hasSkill(longyin.name) and
      target.phase == Player.Play and
      data.card.trueName == "slash" and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = longyin.name,
      cancelable = true,
      prompt = "#tj098__longyin-invoke::" .. target.id,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, {tos = {target}, cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:throwCard(event:getCostData(self).cards, longyin.name, player, player)
    if not data.extraUse then
      target:addCardUseHistory(data.card.trueName, -1)
      data.extraUse = true
    end
    if data.card.color == Card.Red and not player.dead then
      player:drawCards(1, longyin.name)
    end
  end,
})

-- AI (batch3): help a friendly 魔关羽 by discarding the cheapest card, keeping at least one card.
longyin:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or "") or -1)
    local cards = ai:getEnabledCards()
    if not (to and ai:isFriend(to)) or #cards < 2 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return longyin
