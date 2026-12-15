-- 刘封 (tj130__liufeng) / 陷嗣 (tj130__xiansi)
-- adapted from yj/pkg/yj2013/skills/xiansi.lua (FreeKill community package, GPL-3.0); mostly rewritten

local tj130__xiansi = fk.CreateSkill {
  name = "tj130__xiansi",
  derived_piles = "tj130__xiansi_ni",
}

Fk:loadTranslationTable{
  ["tj130__xiansi"] = "陷嗣",
  [":tj130__xiansi"] = "每轮开始或同势力的角色死亡时，你可以选择至多两名角色，将这些角色的各一张牌依次置于你的武将牌上，称为“逆”，你可以用任意的手牌交换这些“逆”。你最多拥有三张“逆”。当其他角色在其回合内使用前“逆”数张牌时， 每有一张牌与“逆”牌中包含的点数相同，其可与你各摸一张牌。",

  ["tj130__xiansi_ni"] = "逆",
  ["#tj130__xiansi-choose"] = "陷嗣：你可以选择至多%arg名角色，将其各一张牌置为“逆”",
  ["#tj130__xiansi-hand"] = "陷嗣：你可以选择任意张手牌，与等量的“逆”交换",
  ["#tj130__xiansi-ni"] = "陷嗣：选择%arg张“逆”收为手牌",
  ["#tj130__xiansi-draw"] = "陷嗣：你使用的%arg与 %src 的“逆”点数相同，是否与其各摸一张牌？",
}

local PILE = "tj130__xiansi_ni"

local spec = {
  anim_type = "control",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = math.min(2, 3 - #player:getPile(PILE))
    local targets = table.filter(room.alive_players, function(p)
      return not p:isNude()
    end)
    local tos = {}
    if n > 0 and #targets > 0 then
      tos = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = n,
        prompt = "#tj130__xiansi-choose:::" .. n,
        skill_name = tj130__xiansi.name,
        cancelable = true,
      })
    elseif #player:getPile(PILE) > 0 and not player:isKongcheng() then
      -- the pile is full: the skill can still be used just to exchange
      if not room:askToSkillInvoke(player, {
        skill_name = tj130__xiansi.name,
        prompt = "#tj130__xiansi-hand",
      }) then return false end
      event:setCostData(self, { tos = {} })
      return true
    end
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if player.dead then return end
      if not p.dead and not p:isNude() and #player:getPile(PILE) < 3 then
        local id
        if p == player then
          local ids = room:askToCards(player, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = tj130__xiansi.name,
            cancelable = false,
          })
          id = ids[1]
        else
          id = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = tj130__xiansi.name,
          })
        end
        if id then
          player:addToPile(PILE, id, true, tj130__xiansi.name)
        end
      end
    end
    if player.dead or player:isKongcheng() or #player:getPile(PILE) == 0 then return end
    -- exchange any number of hand cards with the same number of "ni"
    local hand = room:askToCards(player, {
      min_num = 1,
      max_num = #player:getPile(PILE),
      include_equip = false,
      skill_name = tj130__xiansi.name,
      prompt = "#tj130__xiansi-hand",
      cancelable = true,
    })
    if #hand == 0 then return end
    local ni = player:getPile(PILE)
    if #ni > #hand then
      ni = room:askToCards(player, {
        min_num = #hand,
        max_num = #hand,
        include_equip = false,
        skill_name = tj130__xiansi.name,
        pattern = ".|.|.|" .. PILE,
        prompt = "#tj130__xiansi-ni:::" .. #hand,
        cancelable = false,
        expand_pile = PILE,
      })
      if #ni ~= #hand then
        ni = table.slice(player:getPile(PILE), 1, #hand + 1)
      end
    end
    room:swapCardsWithPile(player, hand, ni, tj130__xiansi.name, PILE, true)
  end,
}

local function canXiansi(player)
  if #player:getPile(PILE) < 3 then
    return table.find(player.room.alive_players, function(p) return not p:isNude() end) ~= nil
  end
  return not player:isKongcheng()
end

tj130__xiansi:addEffect(fk.RoundStart, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj130__xiansi.name) and canXiansi(player)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

tj130__xiansi:addEffect(fk.Death, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj130__xiansi.name) and target ~= player and target.kingdom == player.kingdom and
      canXiansi(player)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- another character uses one of the first X cards in their own turn (X = number of "ni"):
-- if its number matches a "ni", they may draw one card together with you
tj130__xiansi:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj130__xiansi.name) and target ~= player and not target.dead and
      player.room.current == target and data.card.number > 0 then
      local ni = player:getPile(PILE)
      if #ni == 0 or not table.find(ni, function(id)
        return Fk:getCardById(id).number == data.card.number
      end) then return false end
      local n = #player.room.logic:getEventsOfScope(GameEvent.UseCard, #ni + 1, function(e)
        return e.data.from == target
      end, Player.HistoryTurn)
      return n <= #ni
    end
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(target, {
      skill_name = tj130__xiansi.name,
      prompt = "#tj130__xiansi-draw:" .. player.id .. "::" .. data.card:toLogString(),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    if not target.dead then
      target:drawCards(1, tj130__xiansi.name)
    end
    if not player.dead then
      player:drawCards(1, tj130__xiansi.name)
    end
  end,
})

-- AI: take "ni" from enemies only; swap one cheap hand card for the best "ni" when that is an upgrade;
-- the other player's "draw together" offer is accepted only when liufeng is a friend
local function xiansiSwap(ai)
  local player = ai.player
  local hand, ni = table.simpleClone(player:getCardIds("h")), table.simpleClone(player:getPile(PILE))
  if #hand == 0 or #ni == 0 then return nil end
  ai:sortCards(hand, "keep_value")
  ai:sortCards(ni, "keep_value")
  if ai:getCardValue(ni[#ni], "keep_value") > ai:getCardValue(hand[1], "keep_value") then
    return hand[1], ni[#ni]
  end
end

tj130__xiansi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return ai:askToChoosePlayers {
      targets = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end),
      min_num = 0,
      max_num = ai.data[4].num or 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        local ids = p:getCardIds("he")
        logic:throwCard({ ids[1] }, self.skill_name, p, ai.player)
      end,
    }
  end,
})

tj130__xiansi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    if prompt:startsWith("#tj130__xiansi-draw") then
      local liufeng = ai.room:getPlayerById(tonumber(prompt:split(":")[2]))
      return liufeng ~= nil and ai:isFriend(liufeng)
    end
    return xiansiSwap(ai) ~= nil
  end,
})

tj130__xiansi:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local prompt = ai.data[2] or ""
    local data = ai.data[4]
    local hand_id = xiansiSwap(ai)
    if prompt:startsWith("#tj130__xiansi-hand") then
      return hand_id and { hand_id } or {}, 1
    elseif prompt:startsWith("#tj130__xiansi-ni") then
      local cards = ai:getEnabledCards()
      ai:sortCards(cards, "keep_value", true)
      return table.slice(cards, 1, data.min_num + 1), 1
    end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 1
  end,
})

return tj130__xiansi
