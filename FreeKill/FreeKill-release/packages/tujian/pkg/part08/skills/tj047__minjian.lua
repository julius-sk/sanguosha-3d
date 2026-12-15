-- General: 辛宪英 (tj047__xinxianying) / Skill: 敏鉴 (tj047__minjian)
-- 图鉴原创
local minjian = fk.CreateSkill {
  name = "tj047__minjian",
}

Fk:loadTranslationTable{
  ["tj047__minjian"] = "敏鉴",
  [":tj047__minjian"] = "摸牌阶段结束时，若你本阶段摸的牌包含的花色数：为1，本回合“诫节”改为“每名角色出牌阶段限两次”；大于1，你可以回复1点体力且本回合不能对自己使用牌。",

  ["#tj047__minjian-recover"] = "敏鉴：你可以回复1点体力，本回合不能对自己使用牌",
  ["@@tj047__minjian_twice-turn"] = "敏鉴 诫节×2",
  ["@@tj047__minjian_self-turn"] = "敏鉴 不能对自己用牌",
}

local function drawnSuits(player)
  local suits = {}
  player.room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
    for _, move in ipairs(e.data) do
      if move.to == player and move.toArea == Card.PlayerHand and move.moveReason == fk.ReasonDraw then
        for _, info in ipairs(move.moveInfo) do
          local s = Fk:getCardById(info.cardId).suit
          if s ~= Card.NoSuit then table.insertIfNeed(suits, s) end
        end
      end
    end
  end, Player.HistoryPhase)
  return #suits
end

minjian:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(minjian.name) or player.phase ~= Player.Draw then return end
    local n = drawnSuits(player)
    return n == 1 or (n > 1 and player:isWounded())
  end,
  on_cost = function(self, event, target, player, data)
    local n = drawnSuits(player)
    if n == 1 then
      event:setCostData(self, { one = true })
      return true
    end
    return player.room:askToSkillInvoke(player, { skill_name = minjian.name, prompt = "#tj047__minjian-recover" })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if (event:getCostData(self) or {}).one then
      room:setPlayerMark(player, "tj047__minjian_twice-turn", 1)
      room:setPlayerMark(player, "@@tj047__minjian_twice-turn", 1)
    else
      room:recover{ who = player, num = 1, recoverBy = player, skillName = minjian.name }
      if not player.dead then
        room:setPlayerMark(player, "@@tj047__minjian_self-turn", 1)
      end
    end
  end,
})

minjian:addEffect("prohibit", {
  is_prohibited = function(self, from, to, card)
    return card and from == to and from:getMark("@@tj047__minjian_self-turn") > 0
  end,
})

-- AI：受伤时回复
minjian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai) return ai.player:isWounded() end,
})

return minjian
