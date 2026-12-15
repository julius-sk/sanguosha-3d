-- General: tj162__pengyang (彭羕)  Skill: tj162__xiaofan (嚣翻)
-- adapted from ol/xinghe/skills/xiaofan.lua
local xiaofan = fk.CreateSkill{
  name = "tj162__xiaofan",
}

Fk:loadTranslationTable{
  ["tj162__xiaofan"] = "嚣翻",
  [":tj162__xiaofan"] = "当你需要使用或打出牌时，你可以观看牌堆底的X+1张牌，然后可以使用其中你需要的牌并弃置你前X个区域里的牌：1.判定区；2.装备区；3.手牌区。（X为本回合进入弃牌堆中牌的类型数）",

  ["#tj162__xiaofan"] = "嚣翻：观看牌堆底%arg张牌，使用或打出其中你需要的牌",

}

xiaofan:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    local types = {}
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.toArea == Card.DiscardPile then
          for _, info in ipairs(move.moveInfo) do
            table.insertIfNeed(types, Fk:getCardById(info.cardId).type)
          end
        end
      end
      return #types == 3
    end, Player.HistoryTurn)
    room:setPlayerMark(player, "tj162__xiaofan_types-turn", types)
  end
end)

xiaofan:addEffect("viewas", {
  pattern = ".",
  prompt = function(self, player)
    return "#tj162__xiaofan:::"..(#player:getTableMark("tj162__xiaofan_types-turn") + 1)
  end,
  expand_pile = function (self, player)
    local ids = {}
    local draw_pile = Fk:currentRoom().draw_pile
    for i = 0, #player:getTableMark("tj162__xiaofan_types-turn"), 1 do
      if #draw_pile <= i then break end
      table.insert(ids, draw_pile[#draw_pile - i])
    end
    return ids
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  card_filter = function(self, player, to_select, selected)
    if #selected == 0 and table.contains(Fk:currentRoom().draw_pile, to_select) then
      local card = Fk:getCardById(to_select)
      if Fk.currentResponsePattern == nil then
        return player:canUse(card) and not player:prohibitUse(card)
      else
        return Exppattern:Parse(Fk.currentResponsePattern):match(card)
      end
    end
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    return Fk:getCardById(cards[1])
  end,
  before_use = function (self, player, use)
    -- X is fixed when the cards are viewed
    use.extra_data = use.extra_data or {}
    use.extra_data.tj162__xiaofan_x = #player:getTableMark("tj162__xiaofan_types-turn")
  end,
  after_use = function (self, player, use)
    if player.dead then return end
    local x = (use.extra_data or {}).tj162__xiaofan_x or #player:getTableMark("tj162__xiaofan_types-turn")
    local areas = {"j", "e", "h"}
    local to_throw = ""
    for i = 1, x, 1 do
      to_throw = to_throw..areas[i]
    end
    player:throwAllCards(to_throw, xiaofan.name)
  end,
})
xiaofan:addEffect(fk.AfterCardsMove, {
  can_refresh = function (self, event, target, player, data)
    if player:hasSkill(xiaofan.name, true) and #player:getTableMark("tj162__xiaofan_types-turn") < 3 then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          room:addTableMarkIfNeed(player, "tj162__xiaofan_types-turn", Fk:getCardById(info.cardId).type)
        end
      end
    end
  end,
})

-- AI (batch3): use a bottom card only while the area-discard cost is small (judge area / few equips); in responses
-- (jink/peach/...) also when hp is critical.
xiaofan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local player = ai.player
    local x = #player:getTableMark("tj162__xiaofan_types-turn")
    local cost = 0
    if x >= 1 and #player:getCardIds("j") > 0 then cost = cost - 100 end
    if x >= 2 then cost = cost + 40 * #player:getCardIds("e") end
    if x >= 3 then cost = cost + 40 * player:getHandcardNum() end
    local ids = ai:getEnabledCards()
    if ai.command ~= "PlayCard" then
      if #ids == 0 or (cost > 40 and not (player.dying or player.hp <= 1)) then return false end
      return { { ids[1] }, {} }, 1
    end
    if cost > 40 then return nil end
    local best, best_val = nil, 0
    for _, id in ipairs(ids) do
      ai:selectCard(id, true)
      local card = ai:getSelectedCard()
      if card then
        for targets in self:searchTargetSelections(ai) do
          if #targets > 0 then
            local v = ai:getBenefitOfEvents(function(logic)
              logic:useCard { from = player, tos = targets, card = card }
            end) - cost
            if v > best_val then best, best_val = { { id }, targets }, v end
          end
        end
      end
      ai:unSelectAllTargets()
      ai:selectCard(id, false)
    end
    return best, best_val
  end,
})

return xiaofan
