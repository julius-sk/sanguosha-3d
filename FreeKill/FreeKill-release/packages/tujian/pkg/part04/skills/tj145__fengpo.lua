-- General: 马云騄 (tj145__mayunlu)
-- Skill: 凤魄 (tj145__fengpo)
-- adapted from ol/pkg/xinghe/skills/fengpo.lua

local fengpo = fk.CreateSkill{
  name = "tj145__fengpo",
}

Fk:loadTranslationTable{
  ["tj145__fengpo"] = "凤魄",
  [":tj145__fengpo"] = "每回合限两次，当你使用一张即时牌指定一名角色为唯一目标后，你可以选择一项：1.重铸X张牌且此牌额外结算X次；2.摸X张牌且此牌造成的伤害+X（X为其拥有的该即时牌花色的牌数）。",

  ["#tj145__fengpo-invoke"] = "凤魄：你可以对 %dest 发动“凤魄”（X=%arg）",
  ["tj145__fengpo_recast"] = "重铸%arg张牌，此牌额外结算%arg次",
  ["tj145__fengpo_draw"] = "摸%arg张牌，此牌伤害+%arg",
  ["#tj145__fengpo-recast"] = "凤魄：请重铸%arg张牌",
}

---@param to Player
---@param card Card
local function getX(to, card)
  if card.suit == Card.NoSuit then return 0 end
  return #table.filter(to:getCardIds("he"), function(id)
    return Fk:getCardById(id).suit == card.suit
  end)
end

fengpo:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengpo.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      data:isOnlyTarget(data.to) and
      player:usedSkillTimes(fengpo.name, Player.HistoryTurn) < 2 and
      getX(data.to, data.card) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = getX(data.to, data.card)
    local all_choices = { "tj145__fengpo_recast:::"..x, "tj145__fengpo_draw:::"..x, "Cancel" }
    local choices = table.simpleClone(all_choices)
    if #player:getCardIds("he") < x then
      table.remove(choices, 1)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = fengpo.name,
      prompt = "#tj145__fengpo-invoke::"..data.to.id..":"..x,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.to }, choice = choice, extra_data = x })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local x = dat.extra_data
    if dat.choice:startsWith("tj145__fengpo_recast") then
      local cards = room:askToCards(player, {
        min_num = x,
        max_num = x,
        include_equip = true,
        skill_name = fengpo.name,
        prompt = "#tj145__fengpo-recast:::"..x,
        cancelable = false,
      })
      if #cards > 0 then
        room:recastCard(cards, player, fengpo.name)
      end
      data.use.additionalEffect = (data.use.additionalEffect or 0) + x
    else
      player:drawCards(x, fengpo.name)
      data.additionalDamage = (data.additionalDamage or 0) + x
    end
  end,
})

-- AI：伤害牌（【杀】【决斗】【火攻】）对敌人选「摸X张、伤害+X」；对队友/自己的增益牌（【桃】【酒】【无中生有】等）
-- 和对敌人的拆顺类选「重铸X张、额外结算X次」（牌够才行）；其余情况选摸牌（纯收益）。重铸挑最不值钱的牌。
local damage_cards = { slash = true, duel = true, fire_attack = true }
fengpo:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local recast, draw
    for _, c in ipairs(choices) do
      if c:startsWith("tj145__fengpo_recast") then recast = c end
      if c:startsWith("tj145__fengpo_draw") then draw = c end
    end
    local use_event = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = use_event and use_event.data.card
    local parts = (ai.data[6] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    if not (card and to) then return { draw or "Cancel" }, 1 end
    if damage_cards[card.trueName] then
      if ai:isEnemy(to) then return { draw }, 1 end
      return { "Cancel" }, 0 -- 对队友的伤害牌（如【决斗】）不加码
    end
    if recast and (ai:isFriend(to) or card.trueName == "snatch" or card.trueName == "dismantlement") then
      return { recast }, 1
    end
    return { draw }, 1
  end,
})

fengpo:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 1
  end,
})

return fengpo
