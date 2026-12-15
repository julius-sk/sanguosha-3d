-- General: 谋孙鲁育 (tj230__mousunluyu)
-- Skill: 魅步 (tj230__meibu)
-- adapted from mini/pkg/mini_re/skills/meibu.lua (GPL-3.0)
local meibu = fk.CreateSkill{
  name = "tj230__meibu",
  related_skills = { "tj230__zhixi" },
}

Fk:loadTranslationTable{
  ["tj230__meibu"] = "魅步",
  [":tj230__meibu"] = "其他角色的出牌阶段开始时，你可以弃置一张牌，令该角色于本回合内拥有“止息”，然后本回合你视为在其攻击范围内，你获得其因“止息“弃置的牌。",

  ["#tj230__meibu-invoke"] = "魅步：是否弃一张牌，令 %dest 本回合获得“止息”？",
  ["@@tj230__meibu_src-turn"] = "魅步",
}

meibu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(meibu.name) and target.phase == Player.Play and
      target ~= player and not target.dead and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = meibu.name,
      prompt = "#tj230__meibu-invoke::"..target.id,
      cancelable = true,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, {tos = {target}, cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local card = Fk:getCardById(event:getCostData(self).cards[1])
    room:setPlayerMark(player, "@@tj230__meibu_src-turn", 1)
    room:throwCard(card, meibu.name, player, player)
    if target.dead then return end
    room:setPlayerMark(target, "tj230__meibu-turn", 1)
    room:addTableMarkIfNeed(player, "tj230__meibu_targets-round", target.id)
    room:handleAddLoseSkills(target, "tj230__zhixi")
    room.logic:getCurrentEvent():findParent(GameEvent.Turn):addCleaner(function()
      room:handleAddLoseSkills(target, "-tj230__zhixi")
    end)
  end,
})

meibu:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if player:getMark("@@tj230__meibu_src-turn") > 0 then
      for _, move in ipairs(data) do
        if move.skillName == "tj230__zhixi" then
          for _, info in ipairs(move.moveInfo) do
            if table.contains(player.room.discard_pile, info.cardId) then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, move in ipairs(data) do
      if move.skillName == "tj230__zhixi" then
        for _, info in ipairs(move.moveInfo) do
          if table.contains(room.discard_pile, info.cardId) then
            table.insertIfNeed(ids, info.cardId)
          end
        end
      end
    end
    room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonJustMove, meibu.name, nil, true, player)
  end,
})

-- this turn you count as being inside that character's attack range
meibu:addEffect("atkrange", {
  within_func = function(self, from, to)
    return from:getMark("tj230__meibu-turn") > 0 and to:getMark("@@tj230__meibu_src-turn") > 0
  end,
})

-- AI：对手牌≥2 的敌人发动（其出【杀】/锦囊都要弃牌，弃的归我），自己至少留一张牌；弃最不值钱的牌，不弃【桃】。
meibu:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    if not to or not ai:isEnemy(to) or to:getHandcardNum() < 2 or #ai.player:getCardIds("he") < 2 then
      return {}, 0
    end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return meibu
