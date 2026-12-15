-- General: tj002__weicaocao (威曹操)  Skill: 雄威
-- adapted from tenyear/pkg/tenyear_wei/skills/xiongwei.lua (FreeKill community package, GPL-3.0)

local tj002__xiongwei = fk.CreateSkill {
  name = "tj002__xiongwei",
}

Fk:loadTranslationTable{
  ["tj002__xiongwei"] = "雄威",
  [":tj002__xiongwei"] = "你和魏势力角色拼点后，你获得其拼点的牌。若如此做，且其没有“军合”效果，则你可以将任意次数的“军合”转移给其。",

  ["#tj002__xiongwei-give"] = "雄威：你可以将任意次“军合”效果转移给 %dest",

}

tj002__xiongwei:addEffect(fk.PindianFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj002__xiongwei.name) then
      if data.from == player then
        for to, result in pairs(data.results) do
          if to.kingdom == "wei" then
            if result.toCard and player.room:getCardArea(result.toCard) == Card.Processing then
              return true
            end
          end
        end
      elseif table.contains(data.tos, player) and data.from.kingdom == "wei" then
        if data.fromCard and player.room:getCardArea(data.fromCard) == Card.Processing then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards, targets = {}, {}
    if data.from == player then
      for to, result in pairs(data.results) do
        if to.kingdom == "wei" then
          if result.toCard and room:getCardArea(result.toCard) == Card.Processing then
            table.insertTableIfNeed(cards, Card:getIdList(result.toCard))
          end
          table.insertIfNeed(targets, to)
        end
      end
    elseif table.contains(data.tos, player) and data.from.kingdom == "wei" then
      if data.fromCard and room:getCardArea(data.fromCard) == Card.Processing then
        table.insertTableIfNeed(cards, Card:getIdList(data.fromCard))
      end
      table.insertIfNeed(targets, data.from)
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonJustMove, tj002__xiongwei.name, nil, true, player)
    end
    if player:getMark("@tj002__junhe") == 0 then return end
    targets = table.filter(targets, function(p)
      return p:getMark("@tj002__junhe") == 0 and not p.dead
    end)
    if #targets == 0 then return end
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      local n = room:askToNumber(player, {
        skill_name = tj002__xiongwei.name,
        prompt = "#tj002__xiongwei-give::"..p.id,
        min = 1,
        max = player:getMark("@tj002__junhe"),
        cancelable = true,
      })
      if n ~= nil then
        local junheRecord = player:getMark("tj002__junhe_record")
        room:removePlayerMark(player, "@tj002__junhe", n)
        if player:getMark("@tj002__junhe") == 0 then
          room:setPlayerMark(player, "tj002__junhe_record", 0)
        end

        room:addPlayerMark(p, "@tj002__junhe", n)
        room:setPlayerMark(p, "tj002__junhe_record", junheRecord)
        if player:getMark("@tj002__junhe") == 0 then return end
      end
    end
  end,
})

-- 转移“军合”：只给友方，转一半（至少 1 次）
tj002__xiongwei:addAI(Fk.Ltk.AI.newNumberStrategy {
  choose_interaction = function(self, ai)
    local to = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[3] or ""))
    if not (to and ai:isFriend(to)) then return nil end
    return math.max(1, ai.player:getMark("@tj002__junhe") // 2), 1
  end,
})

return tj002__xiongwei
