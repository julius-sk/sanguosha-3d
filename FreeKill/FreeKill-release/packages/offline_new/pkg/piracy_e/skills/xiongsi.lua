
local xiongsi = fk.CreateSkill {
  name = "ofl__xiongsi",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["ofl__xiongsi"] = "凶肆",
  [":ofl__xiongsi"] = "限定技，出牌阶段，若你已累计造成了3点伤害，你可以弃置所有手牌，然后令所有其他角色依次失去1点体力。",

  ["#ofl__xiongsi"] = "凶肆：你可以弃置所有手牌，令所有其他角色各失去1点体力！",

  ["$ofl__xiongsi1"] = "",
  ["$ofl__xiongsi2"] = "",
}

xiongsi:addEffect("active", {
  anim_type = "offensive",
  card_num = 0,
  target_num = 0,
  prompt = "#ofl__xiongsi",
  can_use = function(self, player)
    return player:usedSkillTimes(xiongsi.name, Player.HistoryGame) == 0 and
      player:getMark(xiongsi.name) > 2 and
      table.find(player:getCardIds("h"), function(id)
        return not player:prohibitDiscard(id)
      end)
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    player:throwAllCards("h", xiongsi.name)
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if not p.dead then
        room:loseHp(p, 1, xiongsi.name)
      end
    end
  end,
})

xiongsi:addEffect(fk.Damage, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(xiongsi.name, true) and
      player:getMark(xiongsi.name) < 3
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addPlayerMark(player, xiongsi.name, data.damage)
  end,
})

xiongsi:addAcquireEffect(function (self, player, is_start, src)
  if not is_start then
    local room = player.room
    local n = 0
    room.logic:getActualDamageEvents(1, function (e)
      if e.data.from == player then
        n = n + e.data.damage
        if n > 2 then
          return true
        end
      end
    end, Player.HistoryGame)
    room:setPlayerMark(player, xiongsi.name, n)
  end
end)

return xiongsi
