
local minghun = fk.CreateSkill {
  name = "ofl_evil__minghun",
  related_skills = { "wusheng", "paoxiao" },
}

Fk:loadTranslationTable{
  ["ofl_evil__minghun"] = "冥魂",
  [":ofl_evil__minghun"] = "摸牌阶段，你可以改为展示牌堆顶的两张牌并获得之，若你展示的牌包含："..
  "红色，本回合你获得〖武圣〗；黑色，本回合你获得〖咆哮〗。",
}

minghun:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(minghun.name) and player.phase == Player.Draw and
      not data.phase_end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.phase_end = true
    local ids = room:getNCards(2)
    room:turnOverCardsFromDrawPile(player, ids, minghun.name)
    local skills = {}
    for _, id in ipairs(ids) do
      if Fk:getCardById(id).color == Card.Red then
        table.insertIfNeed(skills, "wusheng")
      elseif Fk:getCardById(id).color == Card.Black then
        table.insertIfNeed(skills, "paoxiao")
      end
    end
    room:delay(1000)
    room:obtainCard(player, ids, true, fk.ReasonJustMove, player, minghun.name)
    if not player.dead then
      skills = table.filter(skills, function (s)
        return not player:hasSkill(s, true)
      end)
      if #skills > 0 then
        room:handleAddLoseSkills(player, skills)
        room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
          room:handleAddLoseSkills(player, "-"..table.concat(skills, "|-"))
        end)
      end
    end
  end,
})

minghun:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return minghun
