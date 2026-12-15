-- General: 谋徐盛 (tj212__mouxusheng)
-- Skill: 疑阵 (tj212__yizhen)
-- adapted from tenyear/pkg/tenyear_mou/skills/yizhen.lua (GPL-3.0)
local tj212__yizhen = fk.CreateSkill {
  name = "tj212__yizhen",
}

Fk:loadTranslationTable{
  ["tj212__yizhen"] = "疑阵",
  [":tj212__yizhen"] = "当你受到伤害后，你可以与伤害来源观看对方手牌并弃置其中一张牌，若这两张牌颜色相同，你获得之。",

  ["#tj212__yizhen-invoke"] = "疑阵：你可以与 %dest 观看对方手牌并弃置其中一张牌，若颜色相同则你获得之",
  ["#tj212__yizhen-discard"] = "疑阵：请弃置 %dest 一张手牌",
}

tj212__yizhen:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(tj212__yizhen.name) and
      data.from and
      data.from ~= player and
      not (data.from:isKongcheng() or player:isKongcheng())
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = tj212__yizhen.name,
      prompt = "#tj212__yizhen-invoke::"..data.from.id,
    }) then
      event:setCostData(self, { tos = { data.from } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room

    local req = Request:new({ player, data.from }, "AskForPoxi")
    req.focus_text = tj212__yizhen.name
    req.receive_decode = false

    req:setData(player, {
      type = "AskForCardsChosen",
      data = { { data.from.general, data.from:getCardIds("h") } },
      extra_data = {
        to = data.from.id,
        min = 1,
        max = 1,
        skillName = tj212__yizhen.name,
        prompt = "#tj212__yizhen-discard::"..data.from.id,
        pattern = ".",
      },
      cancelable = false,
    })
    req:setDefaultReply(player, room:tableRandomPick(data.from:getCardIds("h"), 1))

    req:setData(data.from, {
      type = "AskForCardsChosen",
      data = { { player.general, player:getCardIds("h") } },
      extra_data = {
        to = player.id,
        min = 1,
        max = 1,
        skillName = tj212__yizhen.name,
        prompt = "#tj212__yizhen-discard::"..player.id,
        pattern = ".",
      },
      cancelable = false,
    })
    req:setDefaultReply(data.from, room:tableRandomPick(player:getCardIds("h"), 1))

    req:ask()
    local id1 = req:getResult(player)[1] or room:tableRandomPick(data.from:getCardIds("h"))
    local id2 = req:getResult(data.from)[1] or room:tableRandomPick(player:getCardIds("h"))
    local yes = Fk:getCardById(id1).color == Fk:getCardById(id2).color
    local moves = {}
    table.insert(moves, {
      ids = { id1 },
      from = data.from,
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonDiscard,
      skillName = tj212__yizhen.name,
      proposer = player,
      moveVisible = true,
    })
    table.insert(moves, {
      ids = { id2 },
      from = player,
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonDiscard,
      skillName = tj212__yizhen.name,
      proposer = data.from,
      moveVisible = true,
    })
    room:moveCards(table.unpack(moves))
    if yes and not player.dead then
      local ids = table.filter({ id1, id2 }, function (id)
        return table.contains(room.discard_pile, id)
      end)
      if #ids > 0 then
        room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, tj212__yizhen.name, nil, true, player)
      end
    end
  end,
})

-- AI：只对敌人发动（互弃一张、同色还能全拿）。互看手牌后选哪张牌是 AskForCardsChosen，引擎随机。
tj212__yizhen:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return tj212__yizhen
