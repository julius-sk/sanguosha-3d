-- 方天画戟（图鉴覆盖版，用户 2026-12-14 新规则，4v4 牌堆用这张）：
-- ① 当你使用的【杀】是你最后一张手牌时，可以额外指定两个目标（同标准版）。
-- ② 当你使用【杀】指定一个目标后，你可以弃置一张【杀】，额外指定两个目标。
--    合法目标按这张【杀】的正常目标规则（攻击范围、不能指定自己、禁止技等，AimData:getExtraTargets）；
--    每次使用【杀】限一次（只在指定第一个目标后询问）。新目标从「指定目标后」开始结算。
local skill = fk.CreateSkill {
  name = "#tj__halberd_skill",
  attached_equip = "tj__halberd",
}

Fk:loadTranslationTable{
  ["#tj__halberd_skill"] = "方天画戟",
  ["#tj__halberd-extra"] = "方天画戟：你可以弃置一张【杀】，为此%arg额外指定至多两个目标",
}

local function playEffect(player)
  local room = player.room
  room:broadcastPlaySound("./packages/standard_cards/audio/card/halberd")
  room:setEmotion(player, "./packages/standard_cards/image/anim/halberd")
end

-- ① 最后一张手牌是【杀】
skill:addEffect("targetmod", {
  extra_target_func = function(self, player, skill_, card)
    if player:hasSkill(skill.name) and card and card.trueName == "slash" and not player:isKongcheng() then
      local cards = Card:getIdList(card)
      if #cards > 0 and table.every(player:getCardIds("h"), function(id)
        return table.contains(cards, id)
      end) then
        return 2
      end
    end
  end,
})

skill:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and data.card.trueName == "slash" and #data.tos > 1
  end,
  on_refresh = function(self, event, target, player, data)
    playEffect(player)
  end,
})

-- ② 指定目标后弃一张【杀】，额外指定两个目标
skill:addEffect(fk.TargetSpecified, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and data.firstTarget and
      data.card.trueName == "slash" and
      table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "slash" end) and
      #data:getExtraTargets() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = data:getExtraTargets()
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 2,
      targets = targets,
      pattern = "slash|.|.|hand",
      skill_name = skill.name,
      prompt = "#tj__halberd-extra:::" .. data.card:toLogString(),
      cancelable = true,
      will_throw = true,
    })
    if #tos > 0 and #cards == 1 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    room:throwCard(cost.cards, skill.name, player, player)
    playEffect(player)
    local tos = table.filter(cost.tos, function(p)
      return p:isAlive() and table.contains(data:getExtraTargets(), p)
    end)
    if #tos > 0 then
      data:addTarget(tos)
    end
  end,
})

-- AI：手里有多余的【杀】、能多打至少一个敌人时发动；只挑敌人
local function plan(ai)
  if ai.mem.tj__halberd ~= nil then return ai.mem.tj__halberd end
  local res = false
  local enemies = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
  if #enemies > 0 then
    local cards = ai:getEnabledCards()
    if #cards > 0 then
      ai:sortCards(cards, "keep_value")
      res = { table.slice(enemies, 1, 3), { cards[1] } }
    end
  end
  ai.mem.tj__halberd = res
  return res
end
skill:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local r = plan(ai)
    if not r then return nil, 0 end
    return r[2], 1
  end,
  choose_players = function(self, ai)
    local r = plan(ai)
    if not r then return nil, 0 end
    return r[1], 1
  end,
})

return skill
