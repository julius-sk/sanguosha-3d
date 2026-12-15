
local jiyuz = fk.CreateSkill {
  name = "jiyuz",
  tags = { Skill.Compulsory },
  dynamic_desc = function (self, player, lang)
    if player:getMark("zhenhuan") > 0 then
      return "jiyuz_update"
    end
  end,
}

Fk:loadTranslationTable{
  ["jiyuz"] = "济宇",
  [":jiyuz"] = "锁定技，每当弃牌堆凑齐一组花色或类型后，你获得一张能造成属性伤害的牌（每回合限一次）。"..
  "你每回合首次受到伤害时，令至多X名角色随机获得一张〖济宇〗记录花色或类型的牌（X为当前〖济宇〗记录类型、花色数）。",

  [":jiyuz_update"] = "锁定技，每当弃牌堆凑齐一组花色或类型后，你获得一张能造成属性伤害的牌。"..
  "你每回合首次受到伤害时，防止此伤害，进行一次【闪电】判定。",

  ["@[suits]jiyuz"] = "济宇",
  ["@jiyuz_type"] = "济宇",
  ["#jiyuz-choose"] = "济宇：令至多%arg名角色随机获得一张记录的牌",

  ["$jiyuz1"] = "天心所向，孰能相抗！",
  ["$jiyuz2"] = "黄天有常法，向天而行，此应可兴。",
}

jiyuz:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiyuz.name) and
      player:usedEffectTimes(self.name) == 0 and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.to == player
      end) == 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("zhenhuan") > 0 then
      data:preventDamage()
      local judge = {
        who = player,
        reason = "lightning",
        pattern = ".|2~9|spade",
      }
      room:judge(judge)
      if judge:matchPattern() and not player.dead then
        room:damage{
          to = player,
          damage = 3,
          damageType = fk.ThunderDamage,
          skillName = "lightning_skill",
        }
      end
    else
      local n = #player:getTableMark("@[suits]jiyuz") + #player:getTableMark("@jiyuz_type")
      if n == 0 then return end
      local targets = room:askToChoosePlayers(player, {
        targets = room:getAlivePlayers(false),
        min_num = 1,
        max_num = n,
        skill_name = jiyuz.name,
        prompt = "#jiyuz-choose:::"..n,
        cancelable = false,
      })
      room:sortByAction(targets)
      local suits, types = player:getTableMark("@[suits]jiyuz"), player:getTableMark("@jiyuz_type")
      for _, p in ipairs(targets) do
        if not p.dead then
          local cards = table.filter(room.draw_pile, function (id)
            local card = Fk:getCardById(id)
            return table.contains(suits, card.suit) or
              table.contains(types, card:getTypeString().."_char")
          end)
          if #cards > 0 then
            room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, p, fk.ReasonJustMove, jiyuz.name, nil, false, p)
          end
        end
      end
    end
  end,
})

jiyuz:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(jiyuz.name) and
      (player:getMark("zhenhuan") > 0 or player:usedEffectTimes(self.name, Player.HistoryTurn) == 0) then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile and
          move.extra_data and move.extra_data.jiyuz and move.extra_data.jiyuz[player] then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(room.draw_pile, function (id)
      return Fk:getCardById(id).damage_type and Fk:getCardById(id).damage_type ~= fk.NormalDamage
    end)
    if #cards > 0 then
      room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, jiyuz.name, nil, false, player)
    end
  end,

  can_refresh = function (self, event, target, player, data)
    if player:hasSkill(jiyuz.name, true) then
      for _, move in ipairs(data) do
        if move.toArea == Card.DiscardPile then
          return true
        end
      end
    end
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    for _, move in ipairs(data) do
      if move.toArea == Card.DiscardPile then
        for _, info in ipairs(move.moveInfo) do
          if #player:getTableMark("@[suits]jiyuz") < 4 and
            Fk:getCardById(info.cardId).suit ~= Card.NoSuit then
            room:addTableMarkIfNeed(player, "@[suits]jiyuz", Fk:getCardById(info.cardId).suit)
            if #player:getTableMark("@[suits]jiyuz") == 4 then
              move.extra_data = move.extra_data or {}
              move.extra_data.jiyuz = move.extra_data.jiyuz or {}
              move.extra_data.jiyuz[player] = true
              room:setPlayerMark(player, "@[suits]jiyuz", 0)
            end
          end
          if #player:getTableMark("@jiyuz_type") < 3 then
            room:addTableMarkIfNeed(player, "@jiyuz_type", Fk:getCardById(info.cardId):getTypeString().."_char")
            if #player:getTableMark("@jiyuz_type") == 3 then
              move.extra_data = move.extra_data or {}
              move.extra_data.jiyuz = move.extra_data.jiyuz or {}
              move.extra_data.jiyuz[player] = true
              room:setPlayerMark(player, "@jiyuz_type", 0)
            end
          end
        end
      end
    end
  end,
})

jiyuz:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, jiyuz.name, 0)
  room:setPlayerMark(player, "@[suits]jiyuz", 0)
  room:setPlayerMark(player, "@jiyuz_type", 0)
end)

return jiyuz
