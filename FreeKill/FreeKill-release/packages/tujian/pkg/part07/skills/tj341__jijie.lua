-- General: 群甄姬 (tj341__qunzhenji) / Skill: 己诫
-- original
local jijie = fk.CreateSkill {
  name = "tj341__jijie",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj341__jijie"] = "己诫",
  [":tj341__jijie"] = "锁定技，每回合各限一次，当其他角色于其回合外获得牌/回复体力后，你摸等量张牌/回复等量的体力。",
}

---@param data MoveCardsData[]
local function jijieCount(player, data)
  local n = 0
  for _, move in ipairs(data) do
    if move.to and move.to ~= player and move.toArea == Card.PlayerHand and
      move.to.phase == Player.NotActive then
      for _, info in ipairs(move.moveInfo) do
        if not (move.from == move.to and info.fromArea == Card.PlayerHand) then
          n = n + 1
        end
      end
    end
  end
  return n
end

jijie:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jijie.name) and player:getMark("tj341__jijie_draw-turn") == 0 and
      jijieCount(player, data) > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj341__jijie_draw-turn", 1)
    player:drawCards(jijieCount(player, data), jijie.name)
  end,
})

jijie:addEffect(fk.HpRecover, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jijie.name) and target ~= player and target.phase == Player.NotActive and
      player:getMark("tj341__jijie_recover-turn") == 0 and player:isWounded() and data.num > 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj341__jijie_recover-turn", 1)
    room:recover{
      who = player,
      num = math.min(data.num, player:getLostHp()),
      recoverBy = player,
      skillName = jijie.name,
    }
  end,
})

return jijie
