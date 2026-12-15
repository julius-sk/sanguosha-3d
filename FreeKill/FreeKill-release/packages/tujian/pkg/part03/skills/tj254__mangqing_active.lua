-- General: tj254__zhouyi (周夷)  Skill: 氓情 (the part attached to the other characters)
-- original (attached-skill layout follows shzl/pkg/wind/skills/huangtian_active.lua)

local mangqing_active = fk.CreateSkill {
  name = "tj254__mangqing_active&",
}

Fk:loadTranslationTable{
  ["tj254__mangqing_active&"] = "氓情",
  [":tj254__mangqing_active&"] = "出牌阶段限两次，你可以交给拥有“氓情”的角色一张牌，然后其可以使用此牌，并令你本回合的手牌上限和攻击范围+1。若此牌是装备牌或此牌造成了伤害，其与你各摸一张牌。",

  ["#tj254__mangqing_active"] = "氓情：交给拥有“氓情”的角色一张牌，其可以使用之",
  ["#tj254__mangqing-use"] = "氓情：你可以使用%arg，令 %src 本回合手牌上限和攻击范围+1",
}

mangqing_active:addEffect("active", {
  anim_type = "support",
  prompt = "#tj254__mangqing_active",
  mute = true,
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(mangqing_active.name, Player.HistoryPhase) < 2 and
      table.find(Fk:currentRoom().alive_players, function(p)
        return p ~= player and p:hasSkill("tj254__mangqing")
      end) ~= nil
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select:hasSkill("tj254__mangqing")
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local id = effect.cards[1]
    room:notifySkillInvoked(target, "tj254__mangqing", "support")
    target:broadcastSkillInvoke("tj254__mangqing")
    room:moveCardTo(id, Player.Hand, target, fk.ReasonGive, "tj254__mangqing", nil, true, player)
    if target.dead or not table.contains(target:getCardIds("h"), id) then return end
    local card = Fk:getCardById(id)
    local use = room:askToUseRealCard(target, {
      pattern = { id },
      skill_name = "tj254__mangqing",
      prompt = "#tj254__mangqing-use:" .. player.id .. "::" .. card:toLogString(),
      cancelable = true,
    })
    if not use then return end
    if not player.dead then
      room:addPlayerMark(player, "@tj254__mangqing-turn", 1)
    end
    if card.type == Card.TypeEquip or use.damageDealt then
      if not target.dead then
        target:drawCards(1, "tj254__mangqing")
      end
      if not player.dead then
        player:drawCards(1, "tj254__mangqing")
      end
    end
  end,
})

-- AI（给牌的一方，出牌阶段）：只给友方周夷，而且只给“自己用不上、她用得上”的牌：
--   她那一栏空着、而自己那一栏已有装备的装备牌（她装上后双方各摸一张）；或自己手里多出来的【杀】（≥2 张时给一张）。
-- 周夷被问“是否使用此牌”（askToUseRealCard）时也先找到这里：交给 userealcard_skill 自带的 AI；
--   它不用时，若是她那一栏空着的装备牌就装上（装备牌能让双方各摸一张）。
mangqing_active:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then
        local ret, v = aux:think(ai)
        if ret then return ret, v end
      end
      if ai.data[1] == "userealcard_skill" then
        for _, id in ipairs(ai:getEnabledCards()) do
          local c = Fk:getCardById(id)
          if c.type == Card.TypeEquip and #ai.player:getEquipments(c.sub_type) == 0 then
            return { { id }, {} }, 1
          end
        end
      end
      return nil
    end
    local player = ai.player
    local zhouyi
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if p:hasSkill("tj254__mangqing") and ai:isFriend(p) then zhouyi = p break end
    end
    if not zhouyi then return nil end
    local slashes = {}
    for _, id in ipairs(player:getCardIds("h")) do
      local c = Fk:getCardById(id)
      if c.type == Card.TypeEquip and #zhouyi:getEquipments(c.sub_type) == 0 and
        #player:getEquipments(c.sub_type) > 0 then
        return { { id }, { zhouyi } }, 60
      end
      if c.trueName == "slash" then table.insert(slashes, id) end
    end
    if #slashes >= 2 then return { { slashes[1] }, { zhouyi } }, 20 end
    return nil
  end,
})

return mangqing_active
