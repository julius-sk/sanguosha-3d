-- 谋黄权 (tj079__mouhuangquan) / 推诚 (tj079__tuicheng)
-- adapted from tenyear/pkg/tenyear_mou/skills/tuicheng.lua (FreeKill community package, GPL-3.0)

local tj079__tuicheng = fk.CreateSkill {
  name = "tj079__tuicheng",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj079__tuicheng"] = "推诚",
  [":tj079__tuicheng"] = "锁定技，你交给其他角色牌后，该角色选择一项：1.交给你等量张牌（无法选择你本回合交给其的牌）；2.你摸等量张牌。",

  ["#tj079__tuicheng-give"] = "推诚：交给 %src %arg张牌，或点“取消”其摸%arg张牌",

}

tj079__tuicheng:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj079__tuicheng.name) then
      for _, move in ipairs(data) do
        if move.from == player and move.to and move.to ~= player and move.moveReason == fk.ReasonGive and
          move.toArea == Card.PlayerHand and not move.to.dead then
          return true
        end
      end
    end
  end,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    local tos = {}
    for _, move in ipairs(data) do
      if move.from == player and move.to and move.to ~= player and move.moveReason == fk.ReasonGive and
        move.toArea == Card.PlayerHand then
        table.insertIfNeed(tos, move.to)
      end
    end
    room:sortByAction(tos)
    for _, to in ipairs(tos) do
      if not player:hasSkill(tj079__tuicheng.name) then break end
      if not to.dead then
        event:setCostData(self, {tos = {to}})
        self:doCost(event, target, player, data)
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local n = 0
    for _, move in ipairs(data) do
      if move.from == player and move.to == to and move.moveReason == fk.ReasonGive and
        move.toArea == Card.PlayerHand then
        n = n + #move.moveInfo
      end
    end
    local ids = table.simpleClone(to:getCardIds("he"))
    room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function (e)
      for _, move in ipairs(e.data) do
        if move.from == player and move.to == to and move.moveReason == fk.ReasonGive and
          move.toArea == Card.PlayerHand then
          for _, info in ipairs(move.moveInfo) do
            table.removeOne(ids, info.cardId)
          end
        end
      end
    end, Player.HistoryTurn)
    local cards = room:askToCards(to, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = tj079__tuicheng.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj079__tuicheng-give:"..player.id.."::"..n,
      cancelable = true,
    })
    if #cards == n then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonGive, tj079__tuicheng.name, nil, false, to)
    else
      player:drawCards(n, tj079__tuicheng.name)
    end
  end,
})

return tj079__tuicheng
