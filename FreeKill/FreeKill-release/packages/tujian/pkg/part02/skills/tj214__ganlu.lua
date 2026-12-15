-- General: 吴国太 (tj214__wuguotai) / Skill: 甘露 (tj214__ganlu)
-- adapted from tenyear/pkg/tenyear_ex/skills/ganlu.lua (FreeKill community package, GPL-3.0)
local ganlu = fk.CreateSkill {
  name = "tj214__ganlu",
}

Fk:loadTranslationTable{
  ["tj214__ganlu"] = "甘露",
  [":tj214__ganlu"] = "出牌阶段限一次，你可以令两名角色交换装备区里的牌，然后你可以弃置一张牌并再选择一名角色，从牌堆中将一张随机装备牌置入其装备区空位，然后你摸X张牌（X为其装备区牌数）。",

  ["#tj214__ganlu"] = "甘露：令两名角色交换装备区里的牌",
  ["#tj214__ganlu-choose"] = "甘露：你可以弃置一张牌并选择一名角色，将牌堆中一张随机装备牌置入其装备区空位，然后你摸其装备数张牌",
}

ganlu:addEffect("active", {
  anim_type = "control",
  prompt = "#tj214__ganlu",
  card_num = 0,
  target_num = 2,
  can_use = function(self, player)
    return player:usedSkillTimes(ganlu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected == 0 then
      return true
    elseif #selected == 1 then
      return not (#to_select:getCardIds("e") == 0 and #selected[1]:getCardIds("e") == 0)
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:swapAllCards(player, effect.tos, ganlu.name, "e")
    if player.dead or player:isNude() then return end
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      will_throw = true,
      skill_name = ganlu.name,
      prompt = "#tj214__ganlu-choose",
      cancelable = true,
    })
    if #tos == 0 or #cards == 0 then return end
    local to = tos[1]
    room:throwCard(cards, ganlu.name, player, player)
    if to.dead then return end
    -- a random equip card in the draw pile that fits an empty slot of the target
    local ids = table.filter(room.draw_pile, function (id)
      return Fk:getCardById(id).type == Card.TypeEquip and to:canMoveCardIntoEquip(id, false)
    end)
    if #ids > 0 then
      room:moveCardIntoEquip(to, table.random(ids), ganlu.name, false, player)
    end
    if not player.dead and #to:getCardIds("e") > 0 then
      player:drawCards(#to:getCardIds("e"), ganlu.name)
    end
  end,
})

-- AI: swap so a friend (or me) gains equips from an enemy; the follow-up is handled by the strategy below
ganlu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local best, best_diff = nil, 0
    local alive = ai.room.alive_players
    for _, f in ipairs(alive) do
      if ai:isFriend(f) then
        for _, e in ipairs(alive) do
          if ai:isEnemy(e) then
            local diff = #e:getCardIds("e") - #f:getCardIds("e")
            if diff > best_diff then best, best_diff = { f, e }, diff end
          end
        end
      end
    end
    if best then return { {}, best }, 60 * best_diff end
  end,
})
-- AI: discard my cheapest card; the friend (me first) with the most equips gets the new one, I draw that many
ganlu:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return nil, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
  choose_players = function(self, ai)
    local best = ai.player
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and #p:getCardIds("e") > #best:getCardIds("e") then best = p end
    end
    return { best }, 1
  end,
})

return ganlu
