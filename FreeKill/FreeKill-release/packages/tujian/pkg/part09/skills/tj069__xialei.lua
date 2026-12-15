-- General: 薛灵芸 (tj069__xuelingyun) / Skill: 霞泪
-- adapted from tenyear/pkg/tenyear_huicui/skills/xialei.lua
local xialei = fk.CreateSkill {
  name = "tj069__xialei",
}

Fk:loadTranslationTable{
  ["tj069__xialei"] = "霞泪",
  [":tj069__xialei"] = "当你的红色牌置入弃牌堆后，你可以观看牌堆顶的3张牌，获得其中一张并可以将其余牌置于牌堆底，然后此技能本回合观看牌数-1。",

  ["tj069__xialei_top"] = "将剩余牌置于牌堆顶",
  ["tj069__xialei_bottom"] = "将剩余牌置于牌堆底",
  ["#tj069__xialei-prey"] = "霞泪：获得其中一张牌",

}

xialei:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xialei.name) and player:getMark("tj069__xialei-turn") < 3 then
      local room = player.room
      local toUseOrResponse, toPindian, toConfirm = {}, {}, {}
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          if move.from == player then
            for _, info in ipairs(move.moveInfo) do
              if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                info.beforeCard.color == Card.Red then
                return true
              end
            end
          else
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.Processing then
                if move.moveReason == fk.ReasonUse or move.moveReason == fk.ReasonResponse then
                  table.insert(toUseOrResponse, info.cardId)
                elseif move.moveReason == fk.ReasonPindian then
                  table.insert(toPindian, info.cardId)
                else
                  table.insert(toConfirm, info.cardId)
                end
              end
            end
          end
        end
      end
      if #toUseOrResponse > 0 then
        local move_event = room.logic:getCurrentEvent()
        local parent_event = move_event.parent
        if parent_event.event == GameEvent.UseCard or parent_event.event == GameEvent.RespondCard then
          local use = parent_event.data ---@type UseCardData|RespondCardData
          if use.from == player and use.subcardsFromInfo then
            for _, info in ipairs(use.subcardsFromInfo) do
              if table.removeOne(toUseOrResponse, info.cardId) and info.from == player and
                --(info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                --使用木马里的牌也能发动，故不判fromArea
                info.beforeCard.color == Card.Red then
                return true
              end
            end
          end
        end
      end
      if #toPindian > 0 then
        local move_event = room.logic:getCurrentEvent()
        local parent_event = move_event.parent
        if parent_event.event == GameEvent.Pindian then
          local pindian = parent_event.data ---@type PindianData
          if pindian.from == player and pindian.fromCard.color == Card.Red then
            for _, id in ipairs(room:getSubcardsByRule(pindian.fromCard)) do
              if table.removeOne(toPindian, id) then
                return true
              end
            end
          end
          for to, result in pairs(pindian.results) do
            if to == player and result.toCard.color == Card.Red then
              for _, id in ipairs(room:getSubcardsByRule(result.toCard)) do
                if table.removeOne(toPindian, id) then
                  return true
                end
              end
            end
          end
        end
      end
      if #toConfirm > 0 then
        local can_invoke = false
        local start_id = room.logic:getCurrentEvent().id
        room.logic:getEventsByRule(GameEvent.MoveCards, 1, function(e)
          if e.id < start_id then
            for _, move in ipairs(e.data) do
              for _, info in ipairs(move.moveInfo) do
                if table.removeOne(toConfirm, info.cardId) and move.from == player and
                  (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
                  info.beforeCard.color == Card.Red then
                  can_invoke = true
                  return true
                end
              end
            end
            return (#toConfirm == 0)
          end
        end, 0)
        return can_invoke
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = room:getNCards(3 - player:getMark("tj069__xialei-turn"))
    room:turnOverCardsFromDrawPile(player, ids, xialei.name, false)
    if #ids == 1 then
      room:obtainCard(player, ids, false, fk.ReasonJustMove, player, xialei.name)
    else
      local card = room:askToChooseCard(player, {
        target = player,
        flag = { card_data = {{ "Top", ids }} },
        skill_name = xialei.name,
        prompt = "#tj069__xialei-prey",
      })
      room:obtainCard(player, card, false, fk.ReasonJustMove, player, xialei.name)
      if player.dead then
        room:cleanProcessingArea(ids)
        return
      end
      table.removeOne(ids, card)
      local choice = room:askToChoice(player, {
        choices = { "tj069__xialei_top", "tj069__xialei_bottom" },
        skill_name = xialei.name,
      })
      room:returnCardsToDrawPile(player, ids, xialei.name, choice == "tj069__xialei_top" and "top" or "bottom", false)
    end
    room:addPlayerMark(player, "tj069__xialei-turn", 1)
  end,
})

xialei:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "tj069__xialei-turn", 0)
end)

-- AI: free card, always look. Leftovers stay on top only if my own draw phase is still ahead this turn.
xialei:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
xialei:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local player = ai.player
    if ai.room.current == player and player.phase < Player.Draw then
      return { "tj069__xialei_top" }, 1
    end
    return { "tj069__xialei_bottom" }, 1
  end,
})

return xialei
