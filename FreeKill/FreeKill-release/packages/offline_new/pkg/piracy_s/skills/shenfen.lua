
local shenfen = fk.CreateSkill {
  name = "ofl__shenfen",
}

Fk:loadTranslationTable{
  ["ofl__shenfen"] = "神愤",
  [":ofl__shenfen"] = "出牌阶段限一次，你可以移去6枚“暴怒”标记，对所有其他角色各造成1点伤害，令这些角色弃置所有牌，你翻面。",

  ["#ofl__shenfen"] = "神愤：移去6枚“暴怒”，对所有其他角色造成伤害并弃牌！",
}

shenfen:addEffect("active", {
  anim_type = "big",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(shenfen.name, Player.HistoryPhase) == 0 and player:getMark("@baonu") > 5 and
      #Fk:currentRoom().alive_players > 1
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getOtherPlayers(player) }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    room:removePlayerMark(player, "@baonu", 6)
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        room:damage{
          from = player,
          to = p,
          damage = 1,
          skillName = shenfen.name,
        }
      end
    end
    for _, p in ipairs(room:getOtherPlayers(player)) do
      p:throwAllCards("he", shenfen.name)
    end
    if not player.dead then
      player:turnOver()
    end
  end
})

return shenfen
