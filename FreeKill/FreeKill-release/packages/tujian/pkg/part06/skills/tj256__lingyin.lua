-- General: tj256__ruiji (芮姬)  Skill: tj256__lingyin (铃音)
-- adapted from tenyear/tenyear_huicui/skills/liying.lua
local liying = fk.CreateSkill {
  name = "tj256__lingyin",
}

Fk:loadTranslationTable{
  ["tj256__lingyin"] = "铃音",
  [":tj256__lingyin"] = "每回合限一次，当你于摸牌阶段外获得牌后，你可以将这些牌中的至少一张交给一名其他角色，然后摸等量张牌。若此时为你的回合内，你发动一次“妄缘”。",

  ["#tj256__lingyin1-invoke"] = "铃音：你可以将其中至少一张牌交给一名其他角色，然后摸等量张牌",
  ["#tj256__lingyin2-invoke"] = "铃音：你可以将其中至少一张牌交给一名其他角色，然后摸等量张牌并发动一次“妄缘”",

}

liying:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(liying.name) and player.phase ~= Player.Draw and
      player:usedSkillTimes(liying.name, Player.HistoryTurn) == 0 and
      #player.room:getOtherPlayers(player, false) > 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player:getCardIds("h"), info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.to == player and move.toArea == Player.Hand then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(player:getCardIds("h"), info.cardId) then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    local prompt = "#tj256__lingyin1-invoke"
    if room.current == player and #player:getPile("tj256__wang") < #room.players then
      prompt = "#tj256__lingyin2-invoke"
    end
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = 999,
      targets = room:getOtherPlayers(player, false),
      pattern = tostring(Exppattern{ id = ids }),
      prompt = prompt,
      skill_name = liying.name,
      cancelable = true,
    })
    if #to > 0 and #cards > 0 then
      event:setCostData(self, {tos = to, cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    room:obtainCard(event:getCostData(self).tos[1], cards, false, fk.ReasonGive, player, liying.name)
    if not player.dead then
      player:drawCards(#cards, liying.name)
      if not player.dead and room.current == player and #player:getPile("tj256__wang") < #room.players then
        local skill = Fk.skills["tj256__wangyuan"]
        skill:use(event, target, player, data)
      end
    end
  end,
})

-- AI: we draw back as many as we give, so pass the new cards (peaches kept) to the friend with the fewest
-- hand cards; no friend -> cancel
local function lingyinPlan(ai)
  if ai.mem.tj256__lingyin ~= nil then return ai.mem.tj256__lingyin end
  local plan, to = false, nil
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
  end
  local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
  if to and #cards > 0 then plan = { to, cards } end
  ai.mem.tj256__lingyin = plan
  return plan
end
liying:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = lingyinPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = lingyinPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return liying
