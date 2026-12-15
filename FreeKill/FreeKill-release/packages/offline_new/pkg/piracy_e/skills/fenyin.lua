local fenyin = fk.CreateSkill {
  name = "ofl__fenyin",
}

Fk:loadTranslationTable{
  ["ofl__fenyin"] = "焚音",
  [":ofl__fenyin"] = "出牌阶段限一次，你可以弃置所有手牌，然后对所有其他角色各造成1点火焰伤害。",

  ["#ofl__fenyin"] = "焚音：弃置所有手牌，对所有其他角色各造成1点火焰伤害！",
}

fenyin:addEffect("active", {
  anim_type = "offensive",
  max_phase_use_time = 1,
  card_num = 0,
  target_num = 0,
  prompt = "#ofl__fenyin",
  can_use = function(self, player)
    return player:usedSkillTimes(fenyin.name, Player.HistoryPhase) == 0 and
      table.find(player:getCardIds("h"), function(id)
        return not player:prohibitDiscard(id)
      end)
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    player:throwAllCards("h")
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        room:damage {
          from = player,
          to = p,
          damage = 1,
          damageType = fk.FireDamage,
          skillName = fenyin.name,
        }
      end
    end
  end,
})

return fenyin
