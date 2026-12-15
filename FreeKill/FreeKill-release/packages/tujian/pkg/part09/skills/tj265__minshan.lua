-- General: 徐馨 (tj265__xuxin) / Skill: 愍善
-- adapted from tenyear/pkg/tenyear_huicui/skills/minshan.lua (effect rewritten for the tujian text)
local minshan = fk.CreateSkill {
  name = "tj265__minshan",
}

Fk:loadTranslationTable{
  ["tj265__minshan"] = "愍善",
  [":tj265__minshan"] = "当你受到1点伤害后，你可以声明两个你记录的花色，令一名角色从牌堆顶依次亮出牌直到出现所有声明的花色的牌并获得之。",

  ["#tj265__minshan-choose"] = "愍善：你可以令一名角色从牌堆顶亮出牌，直到出现你声明的花色并获得这些花色的牌",
  ["#tj265__minshan-suit"] = "愍善：声明%arg个你记录的花色",
}

local suit_strs = { "log_spade", "log_heart", "log_club", "log_diamond" }
local suit_ids = { Card.Spade, Card.Heart, Card.Club, Card.Diamond }

minshan:addEffect(fk.Damaged, {
  trigger_times = function (self, event, target, player, data)
    return data.damage
  end,
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(minshan.name) and
      #player:getTableMark("tj265__yuxian_suits-round") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = minshan.name,
      prompt = "#tj265__minshan-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local recorded = player:getTableMark("tj265__yuxian_suits-round")
    local choices = {}
    for i, s in ipairs(suit_ids) do
      if table.contains(recorded, s) then
        table.insert(choices, suit_strs[i])
      end
    end
    if #choices == 0 then return end
    local n = math.min(2, #choices)
    local chosen = choices
    if #choices > n then
      chosen = room:askToChoices(player, {
        choices = choices,
        min_num = n,
        max_num = n,
        skill_name = minshan.name,
        prompt = "#tj265__minshan-suit:::"..n,
        cancelable = false,
      })
    end
    local need = {}
    for _, str in ipairs(chosen) do
      table.insert(need, suit_ids[table.indexOf(suit_strs, str)])
    end
    local declared = table.simpleClone(need)
    local shown, get = {}, {}
    local limit = #room.draw_pile + #room.discard_pile
    while #need > 0 and #shown < limit and not to.dead do
      local ids = room:getNCards(1)
      if #ids == 0 then break end
      room:turnOverCardsFromDrawPile(to, ids, minshan.name)
      table.insert(shown, ids[1])
      local suit = Fk:getCardById(ids[1]).suit
      if table.contains(declared, suit) then
        table.insert(get, ids[1])
        table.removeOne(need, suit)
      end
      room:delay(300)
    end
    if #get > 0 and not to.dead then
      room:obtainCard(to, get, true, fk.ReasonJustMove, to, minshan.name)
    end
    room:cleanProcessingArea(shown)
  end,
})

-- AI：让手牌最少的队友（含自己）亮牌拿牌；声明花色用引擎默认（前两个）
minshan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return { best or ai.player }, 1
  end,
})

return minshan
