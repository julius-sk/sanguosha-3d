-- General: 辛宪英 (tj047__xinxianying) / Skill: 诫节 (tj047__jiejie)
-- 图鉴原创（官方「诫节」的选项不同）；分发主动技的写法参考 shzl/pkg/wind/skills/huangtian.lua
local jiejie = fk.CreateSkill {
  name = "tj047__jiejie",
  attached_skill_name = "tj047__jiejie&",
}

Fk:loadTranslationTable{
  ["tj047__jiejie"] = "诫节",
  [":tj047__jiejie"] = "每名角色出牌阶段限一次，当前回合角色可以令你观看其手牌，然后你可以选择一种花色，若其手牌：1.包含此花色，其本回合使用此花色的牌无次数限制，然后弃置其余花色的手牌；2.不含此花色，其从牌堆或弃牌堆中获得此花色的一张牌。若其本轮以此法向你展示牌所包含的花色数为唯一最多，你视为对其发动一次“清识”。",
}

-- 自己的回合也可以对自己发动：技能拥有者本人也获得分发的主动技
jiejie:addAcquireEffect(function(self, player)
  local room = player.room
  for _, p in ipairs(room.alive_players) do
    room:handleAddLoseSkills(p, "tj047__jiejie&", nil, false, true)
  end
end)

jiejie:addLoseEffect(function(self, player)
  local room = player.room
  if not table.find(room.alive_players, function(p) return p:hasSkill(jiejie.name, true) end) then
    for _, p in ipairs(room.alive_players) do
      room:handleAddLoseSkills(p, "-tj047__jiejie&", nil, false, true)
    end
  end
end)

-- 本回合使用所选花色的牌无次数限制
jiejie:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and table.contains(player:getTableMark("@tj047__jiejie-turn"), card:getSuitString(true))
  end,
})

jiejie:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and table.contains(player:getTableMark("@tj047__jiejie-turn"), data.card:getSuitString(true))
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

-- AI：队友选其没有的花色（获得一张）；敌人选其最少的花色（弃其余花色），至少要弃两张才选
jiejie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local id = tonumber(((ai.data[6] or ""):split(":"))[3] or "")
    local to = id and ai.room:getPlayerById(id)
    if not to then return { "Cancel" }, 0 end
    local cnt = {}
    for _, c in ipairs(to:getCardIds("h")) do
      local s = Fk:getCardById(c):getSuitString(true)
      cnt[s] = (cnt[s] or 0) + 1
    end
    local suits = { "log_spade", "log_heart", "log_club", "log_diamond" }
    if ai:isFriend(to) then
      for _, s in ipairs(suits) do
        if not cnt[s] then return { s }, 1 end
      end
      return { "Cancel" }, 0
    end
    local best, bn
    for _, s in ipairs(suits) do
      if cnt[s] and (not bn or cnt[s] < bn) then best, bn = s, cnt[s] end
    end
    if best and to:getHandcardNum() - bn >= 2 then return { best }, 1 end
    return { "Cancel" }, 0
  end,
})

return jiejie
