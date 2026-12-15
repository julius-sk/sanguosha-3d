
local danlao = fk.CreateSkill {
  name = "mini__danlao",
}

Fk:loadTranslationTable{
  ["mini__danlao"] = "啖酪",
  [":mini__danlao"] = "出牌阶段限一次，你可以摸X张牌，然后将这些牌分配给任意名角色，然后未以此法获得牌的角色可以视为对你使用【杀】（X为存活角色数）。",

  ["#mini__danlao"] = "啖酪：你可以摸%arg张牌并分配",
  ["#mini__danlao-give"] = "啖酪：将这些牌分配给任意名角色，未以获得牌的角色可以视为对你使用【杀】",
  ["#mini__danlao-slash"] = "啖酪：是否视为对 %src 使用【杀】？",

  ["$mini__danlao1"] = "",
  ["$mini__danlao2"] = "",
}

danlao:addEffect("active", {
  anim_type = "drawcard",
  prompt = function(self, player)
    return "#mini__danlao:::" .. #Fk:currentRoom().alive_players
  end,
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  can_use = function (self, player)
    return player:usedSkillTimes(danlao.name, Player.HistoryPhase) == 0
  end,
  on_use = function (self, room, effect)
    local player = effect.from
    local cards = player:drawCards(#room.alive_players, danlao.name)
    if player.dead then return end
    cards = table.filter(player:getCardIds("h"), function(id)
      return table.contains(cards, id)
    end)
    local ret = room:askToYiji(player, {
      min_num = 0,
      max_num = #cards,
      skill_name = danlao.name,
      prompt = "#mini__danlao-give",
      cards = cards,
    })
    if player.dead then return end
    local card = Fk:cloneCard("slash")
    card.skillName = danlao.name
    for _, p in ipairs(room:getAlivePlayers()) do
      if p ~= player and #ret[p.id] == 0 and not p.dead and
        p:canUseTo(card, player, { bypass_times = true, bypass_distances = true }) and
        room:askToSkillInvoke(p, {
          skill_name = danlao.name,
          prompt = "#mini__danlao-slash:"..player.id,
        }) then
        room:useVirtualCard("slash", nil, p, player, danlao.name, true)
      end
    end
  end,
})

return danlao
