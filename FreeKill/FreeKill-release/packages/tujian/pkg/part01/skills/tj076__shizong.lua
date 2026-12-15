-- General: tj076__jiachong (贾充)  Skill: tj076__shizong (恃纵)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shizong.lua (GPL-3.0)
local tj076__shizong = fk.CreateSkill {
  name = "tj076__shizong",
}

Fk:loadTranslationTable{
  ["tj076__shizong"] = "恃纵",
  [":tj076__shizong"] = "当你需要使用一张基本牌时，你可以交给一名其他角色X张牌（X为此技能本回合发动次数）。其可以将一张牌置于牌堆底，视为你使用之。若其不为当前回合角色，此技能本回合失效。",

  ["#tj076__shizong"] = "恃纵：交给一名角色 %arg 张牌，视为使用一张基本牌（先选择使用的牌名和目标，然后交出牌）",
  ["#tj076__shizong-give"] = "恃纵：交给一名其他角色%arg张牌",
  ["#tj076__shizong-put"] = "恃纵：你可以将一张牌置于牌堆底，视为 %src 使用【%arg】",

}

tj076__shizong:addEffect("viewas", {
  pattern = ".|.|.|.|.|basic",
  prompt = function(self, player)
    return "#tj076__shizong:::"..(player:usedSkillTimes(tj076__shizong.name, Player.HistoryTurn) + 1)
  end,
  filter_pattern = {
    min_num = 0,
    max_num = 0,
    pattern = "",
    subcards = {}
  },
  card_filter = Util.FalseFunc,
  interaction_helper = function(self, player)
    local all_names = Fk:getAllCardNames("b")
    local names = player:getViewAsCardNames(tj076__shizong.name, all_names, {})
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  before_use = function(self, player, use)
    local room = player.room
    local n = player:usedSkillTimes(tj076__shizong.name, Player.HistoryTurn)
    local to, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = n,
      max_card_num = n,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      skill_name = tj076__shizong.name,
      prompt = "#tj076__shizong-give:::"..n,
      cancelable = false,
    })
    to = to[1]
    if to ~= room.current then
      room:invalidateSkill(player, tj076__shizong.name, "-turn")
    end
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, tj076__shizong.name, nil, false, player)
    if not to.dead and not to:isNude() then
      local card = room:askToCards(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = tj076__shizong.name,
        prompt = "#tj076__shizong-put:"..player.id.."::"..use.card.name,
        cancelable = true,
      })
      if #card > 0 then
        room:moveCards({
          ids = card,
          from = to,
          toArea = Card.DrawPile,
          moveReason = fk.ReasonJustMove,
          skill_name = tj076__shizong.name,
          drawPilePosition = -1,
        })
      else
        return tj076__shizong.name
      end
    else
      return tj076__shizong.name
    end
  end,
  view_as = function(self, player, cards)
    if not self.interaction.data then return end
    return Fk:cloneCard(self.interaction.data, nil, nil, tj076__shizong.name)
  end,
  enabled_at_play = function(self, player)
    return #player:getCardIds("he") > player:usedSkillTimes(tj076__shizong.name, Player.HistoryTurn) and
      #Fk:currentRoom().alive_players > 1
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getCardIds("he") > player:usedSkillTimes(tj076__shizong.name, Player.HistoryTurn) and
      #Fk:currentRoom().alive_players > 1
  end,
})

-- AI. Only worth it when a friend receives the card (the friend then pays with a card to the pile bottom).
local function shizongFriend(ai)
  local best
  for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
    if ai:isFriend(p) and (best == nil or p:getHandcardNum() > best:getHandcardNum()) then best = p end
  end
  return best
end
local function hasReal(player, name)
  return table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == name end) ~= nil
end
tj076__shizong:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    -- first use of the turn only (one card), and only with a friend to receive it
    local fresh = ai.player:usedSkillTimes(self.skill_name, Player.HistoryTurn) == 0 and shizongFriend(ai) ~= nil
    if ai.command ~= "PlayCard" then
      -- asked to use a jink: pay one card through a friend
      local pattern = ai.data[2]
      if fresh and ai.command == "AskForUseCard" and type(pattern) == "string" and
        Exppattern:Parse(pattern):match(Fk:cloneCard("jink")) then
        return { {}, {}, "jink" }, 1
      end
      return false
    end
    if not fresh then return nil end
    local best, best_v = nil, 0
    for _, name in ipairs({ "peach", "slash" }) do
      local card = Fk:cloneCard(name)
      card.skillName = self.skill_name
      if not hasReal(ai.player, name) and ai.player:canUse(card) then
        local tos = card:getAvailableTargets(ai.player, {})
        local cands = card.skill:getMinTargetNum(ai.player) == 0 and { {} } or table.map(tos, function(p) return { p } end)
        for _, t in ipairs(cands) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = #t > 0 and t or { ai.player }, card = card }
          end) - 40
          if v > best_v then best, best_v = { {}, t, name }, v end
        end
      end
    end
    return best, best_v
  end,
})
-- giving the card(s): cheapest, never a peach, to the friend
tj076__shizong:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local n = ai.data[4].min_c_num or 1
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local cheap = table.filter(cards, function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cheap < n then cheap = cards end
    return table.slice(cheap, 1, n + 1), 1
  end,
  choose_players = function(self, ai)
    local to = shizongFriend(ai)
    if not (to and table.contains(ai:getEnabledTargets(), to)) then to = ai:getEnabledTargets()[1] end
    return { to }, 1
  end,
})
-- receiver: help a friend's use with my cheapest card, refuse an enemy
tj076__shizong:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local from = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[2] or ""))
    if not (from and ai:isFriend(from)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj076__shizong
