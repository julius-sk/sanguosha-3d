-- General: 乐周瑜 (tj192__lezhouyu) / Skill: 平虏
-- original
local pinglu = fk.CreateSkill {
  name = "tj192__pinglu",
}

Fk:loadTranslationTable{
  ["tj192__pinglu"] = "平虏",
  [":tj192__pinglu"] = "出牌阶段，你可以获得攻击范围内每名其他角色各一张随机手牌。你此阶段不能再发动该技能直到这些牌离开你的手牌。",
  ["#tj192__pinglu"] = "平虏：获得攻击范围内每名其他角色各一张随机手牌",
  ["@@tj192__pinglu-inhand-phase"] = "平虏",
}

local MARK = "@@tj192__pinglu-inhand-phase"

pinglu:addEffect("active", {
  anim_type = "control",
  prompt = "#tj192__pinglu",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    if table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark(MARK) > 0
    end) then return false end
    return table.find(Fk:currentRoom().alive_players, function(p)
      return p ~= player and player:inMyAttackRange(p) and not p:isKongcheng()
    end) ~= nil
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.filter(room:getOtherPlayers(player), function(p)
      return player:inMyAttackRange(p) and not p:isKongcheng()
    end)
    if #targets == 0 then return end
    room:doIndicate(player, targets)
    for _, p in ipairs(targets) do
      if player.dead then break end
      if not p.dead and not p:isKongcheng() then
        local id = table.random(p:getCardIds("h"))
        room:obtainCard(player, id, false, fk.ReasonPrey, player, pinglu.name, MARK)
      end
    end
  end,
})

-- AI：模拟从攻击范围内每名有手牌的其他角色各拿一张，敌多友少时才发动
pinglu:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 6,
  think = function(self, ai)
    local player = ai.player
    local v = ai:getBenefitOfEvents(function(logic)
      for _, p in ipairs(ai.room:getOtherPlayers(player)) do
        if player:inMyAttackRange(p) and not p:isKongcheng() then
          logic:obtainCard(player, p:getCardIds("h")[1], false, fk.ReasonPrey, player, self.skill_name)
        end
      end
    end)
    if v > 0 then return { {}, {} }, v end
  end,
})

return pinglu
