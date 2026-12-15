-- General: 武关羽 (tj096__wuguanyu)
-- Skill: 义贤 (tj096__yixian)
-- adapted from tenyear/pkg/tenyear_sp/skills/yixian.lua (GPL-3.0)
local tj096__yixian = fk.CreateSkill {
  name = "tj096__yixian",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj096__yixian"] = "义贤",
  [":tj096__yixian"] = "限定技，出牌阶段，你可以选择一项：1.获得场上所有装备牌，然后你依次选择是否令被你获得牌的角色摸X张牌（X为其因此被你获得的牌数）并回复1点体力；2.获得弃牌堆中所有装备牌。",

  ["#tj096__yixian"] = "义贤：选择一项",
  ["tj096__yixian_field"] = "获得场上的装备牌",
  ["tj096__yixian_discard"] = "获得弃牌堆里的装备牌",
  ["#tj096__yixian-repay"] = "义贤：是否令 %dest 摸%arg张牌并回复1点体力？",
}

tj096__yixian:addEffect("active", {
  anim_type = "control",
  prompt = "#tj096__yixian",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj096__yixian.name, Player.HistoryGame) == 0
  end,
  interaction = UI.OptionBox { options = { "tj096__yixian_field", "tj096__yixian_discard" }, direct_send = true },
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    if self.interaction.data == "tj096__yixian_field" then
      local dat = {}
      local cards = {}
      local equips = {}
      for _, p in ipairs(room.alive_players) do
        equips = p:getCardIds("e")
        if #equips > 0 then
          dat[p.id] = #equips
          table.insertTable(cards, equips)
        end
      end
      if #cards == 0 then return end
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, tj096__yixian.name, nil, false, player)
      if player.dead then return end
      for _, p in ipairs(room:getAlivePlayers()) do
        if not p.dead then
          local n = dat[p.id]
          if n and n > 0 and room:askToSkillInvoke(player, {
            skill_name = tj096__yixian.name,
            prompt = "#tj096__yixian-repay::"..p.id..":"..n,
          }) then
            p:drawCards(n, tj096__yixian.name)
            if not p.dead and p:isWounded() then
              room:recover{
                who = p,
                num = 1,
                recoverBy = player,
                skillName = tj096__yixian.name,
              }
            end
            if player.dead then break end
          end
        end
      end
    elseif self.interaction.data == "tj096__yixian_discard" then
      local equips = table.filter(room.discard_pile, function(id)
        return Fk:getCardById(id).type == Card.TypeEquip
      end)
      if #equips > 0 then
        room:moveCardTo(equips, Card.PlayerHand, player, fk.ReasonPrey, tj096__yixian.name, nil, false, player)
      end
    end
  end,
})

-- AI（限定技）：敌人装备≥2（且多于友方的）时拿场上装备，弃牌堆装备≥3 时拿弃牌堆；
-- 拿完后只回报友方（含自己）
tj096__yixian:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local enemy_e, friend_e = 0, 0
    for _, p in ipairs(ai.room.alive_players) do
      if p ~= ai.player then
        if ai:isEnemy(p) then enemy_e = enemy_e + #p:getCardIds("e")
        else friend_e = friend_e + #p:getCardIds("e") end
      end
    end
    if enemy_e >= 2 and enemy_e > friend_e then
      return { {}, {}, "tj096__yixian_field" }, 50 * enemy_e
    end
    local pile = #table.filter(ai.room.discard_pile, function(id)
      return Fk:getCardById(id).type == Card.TypeEquip
    end)
    if pile >= 3 then return { {}, {}, "tj096__yixian_discard" }, 30 * pile end
  end,
})
tj096__yixian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})

return tj096__yixian
