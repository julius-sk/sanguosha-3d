
local nigu = fk.CreateSkill {
  name = "ofl_shi__nigu",
}

Fk:loadTranslationTable{
  ["ofl_shi__nigu"] = "逆固",
  [":ofl_shi__nigu"] = "出牌阶段限一次，你可以弃置一张手牌，令所有其他角色依次交给你一张牌，然后你下X次造成的伤害+1"..
  "（X为未交给你与弃置牌颜色相同牌的角色数）。",

  ["#ofl_shi__nigu"] = "逆固：弃置一张手牌，令所有其他角色交给你一张牌，若颜色不同你造成伤害+1",
  ["#ofl_shi__nigu-give"] = "逆固：交给 %src 一张牌，若不为%arg则其下次造成伤害+1",
  ["@ofl_shi__nigu"] = "逆固增伤",

  ["$ofl_shi__nigu1"] = "诸卿若不奉我，便是已有反心！",
  ["$ofl_shi__nigu2"] = "正值尽忠死战之时，何故生此迟疑！",
  ["$ofl_shi__nigu3"] = "天子若有他意，我亦当复改图！",
  ["$ofl_shi__nigu4"] = "我令既不得行，我刑当得行也！",
}

nigu:addEffect("active", {
  audio_index = { 1, 2 },
  anim_type = "control",
  prompt = "#ofl_shi__nigu",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(nigu.name, Player.HistoryPhase) == 0
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return not player:prohibitDiscard(to_select) and
      table.contains(player:getCardIds("h"), to_select)
  end,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local color = Fk:getCardById(effect.cards[1]):getColorString()
    room:throwCard(effect.cards, nigu.name, player, player)
    if player.dead then return end
    local n = 0
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        if p:isNude() then
          n = n + 1
        else
          local card = room:askToCards(p, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = nigu.name,
            prompt = "#ofl_shi__nigu-give:"..player.id.."::"..color,
            cancelable = false,
          })
          if Fk:getCardById(card[1]):getColorString() ~= color then
            n = n + 1
          end
          room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonGive, nigu.name, nil, false, p)
          if player.dead then return end
        end
      end
    end
      room:addPlayerMark(player, "@ofl_shi__nigu", n)
  end,
})

nigu:addEffect(fk.DamageCaused, {
  audio_index = { 3, 4 },
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@ofl_shi__nigu") > 0
  end,
  on_use = function (self, event, target, player, data)
    player.room:removePlayerMark(player, "@ofl_shi__nigu", 1)
    data:changeDamage(1)
  end,
})

return nigu
