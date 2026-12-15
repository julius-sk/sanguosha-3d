
local boming = fk.CreateSkill {
  name = "boming",
}

Fk:loadTranslationTable{
  ["boming"] = "博名",
  [":boming"] = "你获得过牌的回合结束时，你可以展示所有手牌，令至多X名角色各摸一张牌（X为本次与上次展示牌中相同的牌数），"..
  "若恰好令X名角色摸牌，你可以使用一张手牌。",

  ["#boming-invoke"] = "博名：你可以展示所有手牌，若其中有上次展示的牌，你可以令角色摸牌",
  ["#boming-choose"] = "博名：令至多%arg名角色各摸一张牌，若恰好为%arg名角色，你可以使用一张手牌",
  ["#boming-use"] = "博名：你可以使用一张手牌",
  ["@@boming-inhand"] = "博名",

  ["$boming1"] = "怀仁德于胸，而视危亡无物。",
  ["$boming2"] = "经纪振赡，以昭仁厚。",
}

boming:addEffect(fk.TurnEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(boming.name) and not player:isKongcheng() and
      #player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.to == player and move.toArea == Card.PlayerHand then
            return true
          end
        end
      end, Player.HistoryTurn) > 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = boming.name,
      prompt = "#boming-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = player:getCardIds("h")
    local n = 0
    for _, id in ipairs(cards) do
      room:setCardMark(Fk:getCardById(id), "@@boming-inhand", 1)
      if table.contains(player:getTableMark(boming.name), id) then
        n = n + 1
      end
    end
    room:setPlayerMark(player, boming.name, cards)
    player:showCards(cards)
    if n == 0 or player.dead then return end
    local tos = room:askToChoosePlayers(player, {
      targets = room:getAlivePlayers(false),
      min_num = 1,
      max_num = n,
      skill_name = boming.name,
      prompt = "#boming-choose:::"..n,
      cancelable = true,
    })
    if #tos == 0 then return end
    room:sortByAction(tos)
    for _, p in ipairs(tos) do
      if not p.dead then
        p:drawCards(1, boming.name)
      end
    end
    if #tos == n and not player:isKongcheng() then
      room:askToUseRealCard(player, {
        pattern = player:getCardIds("h"),
        skill_name = boming.name,
        prompt = "#boming-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
    end
  end,
})

return boming
