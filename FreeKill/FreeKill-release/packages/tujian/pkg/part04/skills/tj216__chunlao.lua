-- General: 谋程普 (tj216__mouchengpu) / Skill: 醇醪
-- 濒死时用“醇”视为使用【酒】的部分 adapted from ol/pkg/ol_exyj/skills/chunlao.lua (GPL-3.0)；其余原创。
-- 判断：
--   * 出牌阶段结束时「将其置为醇」：本出牌阶段你使用过、此时仍在弃牌堆里的【杀】全部置为“醇”；
--   * 「其视为使用一张【酒】」：濒死时由濒死角色使用；你需要使用【酒】时由你使用；
--   * 之后的追加效果（摸牌、回复、移动、下一张伤害牌的效果）都由你（程普）获得；
--   * 普通【杀】、毒【杀】等其他“醇”没有追加效果。
local chunlao = fk.CreateSkill {
  name = "tj216__chunlao",
  derived_piles = "tj216__chun",
}

Fk:loadTranslationTable{
  ["tj216__chunlao"] = "醇醪",
  [":tj216__chunlao"] = "出牌阶段结束时，若出牌阶段你使用过【杀】，则你可以将其置于你的武将牌上作为“醇”。弃牌阶段开始时，若你没有“醇”，你可以将任意张【杀】置为“醇”；一名角色处于濒死状态或你需要使用【酒】时，你可以移去一张“醇”，若如此做，其视为使用一张【酒】。然后若此“醇”为雷【杀】，你摸两张牌，你的下一张伤害牌无法被响应；火【杀】，你回复1点体力，你的下一张伤害牌额外结算一次；冰【杀】，你移动场上一张牌，你的下一张伤害牌造成伤害后，因此受伤的角色翻面。",

  ["tj216__chun"] = "醇",
  ["#tj216__chunlao-put"] = "醇醪：是否将本阶段使用过的【杀】置为“醇”？",
  ["#tj216__chunlao-discard"] = "醇醪：你可以将任意张【杀】置为“醇”",
  ["#tj216__chunlao-dying"] = "醇醪：你可以移去一张“醇”，视为 %dest 使用一张【酒】",
  ["#tj216__chunlao"] = "醇醪：移去一张“醇”，视为使用一张【酒】",
  ["@@tj216__chunlao_thunder"] = "醇·雷",
  ["@@tj216__chunlao_fire"] = "醇·火",
  ["@@tj216__chunlao_ice"] = "醇·冰",
}

local PILE = "tj216__chun"

--- 移去“醇”之后的追加效果
local function afterChun(player, id)
  local room = player.room
  if player.dead then return end
  local name = Fk:getCardById(id).name
  if name == "thunder__slash" then
    player:drawCards(2, chunlao.name)
    room:setPlayerMark(player, "@@tj216__chunlao_thunder", 1)
  elseif name == "fire__slash" then
    if player:isWounded() then
      room:recover{ who = player, num = 1, recoverBy = player, skillName = chunlao.name }
    end
    room:setPlayerMark(player, "@@tj216__chunlao_fire", 1)
  elseif name == "ice__slash" then
    local tos = room:askToChooseToMoveCardInBoard(player, { skill_name = chunlao.name, cancelable = true })
    if #tos == 2 then
      room:askToMoveCardInBoard(player, { target_one = tos[1], target_two = tos[2], skill_name = chunlao.name })
    end
    room:setPlayerMark(player, "@@tj216__chunlao_ice", 1)
  end
end

-- 出牌阶段结束时
chunlao:addEffect(fk.EventPhaseEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(chunlao.name) or player.phase ~= Player.Play then return false end
    local ids = {}
    player.room.logic:getEventsOfScope(GameEvent.UseCard, 999, function(e)
      local use = e.data
      if use.from == player and use.card.trueName == "slash" then
        for _, id in ipairs(Card:getIdList(use.card)) do
          if table.contains(player.room.discard_pile, id) then table.insertIfNeed(ids, id) end
        end
      end
    end, Player.HistoryPhase)
    if #ids > 0 then
      event:setCostData(self, { cards = ids })
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, { skill_name = chunlao.name, prompt = "#tj216__chunlao-put" })
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile(PILE, event:getCostData(self).cards, true, chunlao.name, player)
  end,
})

-- 弃牌阶段开始时，没有“醇”：将任意张【杀】置为“醇”
chunlao:addEffect(fk.EventPhaseStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chunlao.name) and player.phase == Player.Discard and
      #player:getPile(PILE) == 0 and
      table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "slash" end)
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 999,
      include_equip = false,
      skill_name = chunlao.name,
      pattern = "slash",
      prompt = "#tj216__chunlao-discard",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile(PILE, event:getCostData(self).cards, true, chunlao.name, player)
  end,
})

-- 一名角色处于濒死状态
chunlao:addEffect(fk.AskForPeaches, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chunlao.name) and target.dying and #player:getPile(PILE) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = chunlao.name,
      cancelable = true,
      pattern = ".|.|.|" .. PILE,
      prompt = "#tj216__chunlao-dying::" .. target.id,
      expand_pile = PILE,
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    room:moveCardTo(id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, chunlao.name, nil, true, player)
    if not target.dead then
      local card = Fk:cloneCard("analeptic")
      card.skillName = chunlao.name
      room:useCard{ card = card, from = target, tos = { target }, extra_data = { analepticRecover = true } }
    end
    afterChun(player, id)
  end,
})

-- 你需要使用【酒】时
chunlao:addEffect("viewas", {
  pattern = "analeptic",
  prompt = "#tj216__chunlao",
  expand_pile = PILE,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getPile(PILE), to_select)
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("analeptic")
    c.skillName = chunlao.name
    c:addFakeSubcards(cards)
    return c
  end,
  before_use = function(self, player, use)
    local room = player.room
    local id = use.card.fake_subcards[1]
    use.extra_data = use.extra_data or {}
    use.extra_data.tj216__chun = id
    room:moveCardTo(id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, chunlao.name, nil, true, player)
  end,
  after_use = function(self, player, use)
    afterChun(player, use.extra_data and use.extra_data.tj216__chun)
  end,
  enabled_at_play = function(self, player)
    return #player:getPile(PILE) > 0
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getPile(PILE) > 0
  end,
})

-- 下一张伤害牌的效果
chunlao:addEffect(fk.CardUsing, {
  can_refresh = function(self, event, target, player, data)
    return target == player and data.card.is_damage_card and
      (player:getMark("@@tj216__chunlao_thunder") > 0 or player:getMark("@@tj216__chunlao_fire") > 0 or
        player:getMark("@@tj216__chunlao_ice") > 0)
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("@@tj216__chunlao_thunder") > 0 then
      room:setPlayerMark(player, "@@tj216__chunlao_thunder", 0)
      data.disresponsiveList = table.simpleClone(room.players)
    end
    if player:getMark("@@tj216__chunlao_fire") > 0 then
      room:setPlayerMark(player, "@@tj216__chunlao_fire", 0)
      data.additionalEffect = (data.additionalEffect or 0) + 1
    end
    if player:getMark("@@tj216__chunlao_ice") > 0 then
      room:setPlayerMark(player, "@@tj216__chunlao_ice", 0)
      data.extra_data = data.extra_data or {}
      data.extra_data.tj216__chunlao_ice = player.id
    end
  end,
})

chunlao:addEffect(fk.Damaged, {
  can_refresh = function(self, event, target, player, data)
    if target ~= player or not data.card then return false end
    local e = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    return e and e.data.card == data.card and e.data.extra_data and e.data.extra_data.tj216__chunlao_ice ~= nil
  end,
  on_refresh = function(self, event, target, player, data)
    if not player.dead then player:turnOver() end
  end,
})

-- AI：用过的杀总是存为“醇”；弃牌阶段把手里的杀都存为“醇”；有角色濒死时只救队友，优先用雷>火>冰的“醇”。
-- 出牌阶段不主动把“醇”当【酒】用（濒死自救由引擎默认的转化技响应处理）
local chun_order = { thunder__slash = 1, fire__slash = 2, ice__slash = 3 }
chunlao:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
chunlao:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local prompt = ai.data[2] or ""
    local cards = ai:getEnabledCards()
    if prompt:startsWith("#tj216__chunlao-dying") then
      local parts = prompt:split(":")
      local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
      if not (to and ai:isFriend(to)) or #cards == 0 then return {}, 0 end
      table.sort(cards, function(a, b)
        return (chun_order[Fk:getCardById(a).name] or 9) < (chun_order[Fk:getCardById(b).name] or 9)
      end)
      return { cards[1] }, 1
    end
    return cards, #cards
  end,
})

return chunlao
