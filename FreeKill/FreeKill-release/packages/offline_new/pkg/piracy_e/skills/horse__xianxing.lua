local xianxing = fk.CreateSkill {
  name = "horse__xianxing",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["horse__xianxing"] = "先行",
  [":horse__xianxing"] = "锁定技，每轮开始时，你与所有角色共同拼点，若你：赢，你执行一个额外回合；没赢，你对你造成1点伤害"..
  "并获得所有点数小于你的拼点牌。",
}

local U = require "packages.utility.utility"

xianxing:addEffect(fk.RoundStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(xianxing.name) and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return player:canPindian(p)
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return player:canPindian(p)
    end)
    room:doIndicate(player, targets)
    local pindian = U.jointPindian(player, targets, xianxing.name)
    if player.dead then return end
    if pindian.winner == player then
      player:gainAnExtraTurn()
    else
      room:damage {
        from = player,
        to = player,
        damage = 1,
        skillName = xianxing.name,
      }
      if player.dead then return end
      local cards = {}
      for _, result in pairs(pindian.results) do
        if result and pindian.fromCard and result.toCard and
          pindian.fromCard.number > result.toCard.number then
          table.insertTableIfNeed(cards, Card:getIdList(result.toCard))
        end
      end
      cards = table.filter(cards, function (id)
        return table.contains(room.discard_pile, id)
      end)
      if #cards > 0 then
        room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, xianxing.name, nil, true, player)
      end
    end
  end,
})

return xianxing
