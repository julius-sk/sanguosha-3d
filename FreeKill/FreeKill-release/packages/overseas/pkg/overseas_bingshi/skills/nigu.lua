
local nigu = fk.CreateSkill {
  name = "os__nigu",
}

Fk:loadTranslationTable{
  ["os__nigu"] = "逆固",
  [":os__nigu"] = "出牌阶段限一次，你可以弃置至少一张花色不同的牌，令攻击范围内的角色同时选择是否交给你一张牌。",

  ["#os__nigu"] = "逆固：弃置至少一张花色不同的牌，令攻击范围内的角色选择是否交给你一张牌",
  ["#os__nigu-give"] = "逆固：你可交给 %src 一张牌",

  ["$os__nigu1"] = "冥顽不化，当死无赦。",
  ["$os__nigu2"] = "从马者生，言鹿者死。",
  ["$os__nigu3"] = "尔等既识时务，当知何以自处。",
  ["$os__nigu4"] = "尔等性命，皆在此顺逆之间。",
}

nigu:addEffect("active", {
  audio_index = { 1, 2 },
  anim_type = "control",
  prompt = "#os__nigu",
  min_card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(nigu.name, Player.HistoryPhase) == 0
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    return not player:prohibitDiscard(to_select) and
      not table.find(selected, function (id)
        return Fk:getCardById(id):compareSuitWith(Fk:getCardById(to_select))
      end)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:throwCard(effect.cards, nigu.name, player, player)
    if player.dead then return end
    local targets = table.filter(room:getAlivePlayers(), function (p)
      return player:inMyAttackRange(p)
    end)
    if #targets == 0 then return end
    room:doIndicate(player, targets)
    local result = room:askToJointCards(player, {
      players = targets,
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = nigu.name,
      cancelable = true,
      prompt = "#os__nigu-give:"..player.id,
    })
    local moves = {}
    for _, p in ipairs(targets) do
      if #result[p] > 0 then
        table.insert(moves, {
          ids = result[p],
          from = p,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonGive,
          skillName = nigu.name,
        })
      end
    end

    if next(moves) then
      room:moveCards(table.unpack(moves))
    end
  end,
})

return nigu
