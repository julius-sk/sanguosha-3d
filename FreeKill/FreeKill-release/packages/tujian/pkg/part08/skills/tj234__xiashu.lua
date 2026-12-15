-- General: 阚泽 (tj234__hanze)
-- Skill: 下书 (tj234__xiashu)
-- adapted from ol/pkg/xinghe/skills/xiashu.lua

local xiashu = fk.CreateSkill{
  name = "tj234__xiashu",
}

Fk:loadTranslationTable{
  ["tj234__xiashu"] = "下书",
  [":tj234__xiashu"] = "准备阶段或结束阶段限一次，你可以将所有手牌交给一名其他角色，然后该角色亮出任意数量的手牌，你选择一项：1.获得其亮出的手牌；2.获得其未亮出的手牌。",

  ["#tj234__xiashu-choose"] = "下书：你可以将所有手牌交给一名其他角色，其亮出任意张手牌，你获得亮出或未亮出的牌",
  ["#tj234__xiashu-card"] = "下书：请亮出任意张手牌，%src 选择获得你亮出或未亮出的手牌",
  ["tj234__xiashu_show"] = "获得亮出的手牌",
  ["tj234__xiashu_noshow"] = "获得未亮出的手牌（%arg张）",
  ["#tj234__xiashu-choice"] = "下书：选择获得 %dest 的牌",
}

-- perform one "下书": give all hand cards to another role, it reveals some, you take one part
---@param player ServerPlayer
---@param to ServerPlayer
local function doXiashu(player, to)
  local room = player.room
  local skill_name = "tj234__xiashu"
  room:moveCardTo(player:getCardIds("h"), Card.PlayerHand, to, fk.ReasonGive, skill_name, nil, false, player)
  if player.dead or to.dead or to:isKongcheng() then return end
  local cards = room:askToCards(to, {
    min_num = 0,
    max_num = 999,
    include_equip = false,
    skill_name = skill_name,
    prompt = "#tj234__xiashu-card:"..player.id,
    cancelable = true,
  })
  if #cards > 0 then
    to:showCards(cards)
  end
  if player.dead or to.dead then return end
  local choices = {}
  if #cards > 0 then
    table.insert(choices, "tj234__xiashu_show")
  end
  local x = to:getHandcardNum() - #cards
  if x > 0 then
    table.insert(choices, "tj234__xiashu_noshow:::" .. tostring(x))
  end
  if #choices == 0 then return end
  local choice = room:askToViewCardsAndChoice(player, {
    cards = cards,
    choices = choices,
    skill_name = skill_name,
    prompt = "#tj234__xiashu-choice::"..to.id,
  })
  if choice == nil or choice == "" then choice = choices[1] end
  if choice ~= "tj234__xiashu_show" then
    cards = table.filter(to:getCardIds("h"), function (id)
      return not table.contains(cards, id)
    end)
  end
  if #cards > 0 then
    room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, skill_name, nil, choice == "tj234__xiashu_show", player)
  end
end

xiashu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xiashu.name) and
      (player.phase == Player.Start or player.phase == Player.Finish) and
      not player:isKongcheng() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = xiashu.name,
      prompt = "#tj234__xiashu-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    doXiashu(player, event:getCostData(self).tos[1])
  end,
})

-- AI：只对手牌比自己多至少两张的敌人发动（预计拿回一半）；被下书时亮出最不值钱的一半
xiashu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local h = ai.player:getHandcardNum()
    local best, best_v = nil, 0
    for _, t in ipairs(ai:getEnabledTargets()) do
      local gain = (h + t:getHandcardNum()) // 2 - h
      if ai:isEnemy(t) and gain > best_v then best, best_v = t, gain end
    end
    if best then return { best }, best_v * 50 end
    return {}, 0
  end,
})
xiashu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, math.max(1, #cards // 2) + 1), 1
  end,
})

return xiashu
