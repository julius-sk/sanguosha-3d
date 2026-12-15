-- General: 界朱治 (tj226__jiezhuzhi) / Skill: 安国
-- adapted from tenyear/pkg/tenyear_ex/skills/anguo.lua
local anguo = fk.CreateSkill {
  name = "tj226__anguo",
}

Fk:loadTranslationTable{
  ["tj226__anguo"] = "安国",
  [":tj226__anguo"] = "出牌阶段限一次，你可以选择一名其他角色，若其手牌数/体力值/装备区内的牌数为全场最少，其摸一张牌/回复1点体力/随机使用一张装备牌。若该角色有未执行的分支且你满足条件，你执行之。若你与其执行了所有三项，你可以重铸任意张牌。",

  ["#tj226__anguo"] = "安国：令一名其他角色执行效果",
  ["#tj226__anguo-recast"] = "安国：你可以重铸任意张牌",

}

local function doAnguo(player, anguo_type, source)
  local room = player.room
  if anguo_type == "draw" then
    if table.every(room.alive_players, function (p)
        return p:getHandcardNum() >= player:getHandcardNum()
      end) then
      player:drawCards(1, anguo.name)
      return true
    end
  elseif anguo_type == "recover" then
    if player:isWounded() and table.every(room.alive_players, function (p)
        return p.hp >= player.hp
      end) then
      room:recover{
        who = player,
        num = 1,
        recoverBy = source,
        skillName = anguo.name,
      }
      return true
    end
  elseif anguo_type == "equip" then
    if table.every(room.alive_players, function (p)
        return #p:getCardIds("e") >= #player:getCardIds("e")
      end) then
      local cards = {}
      for _, id in ipairs(room.draw_pile) do
        local card = Fk:getCardById(id)
        if card.type == Card.TypeEquip and player:canUseTo(card, player) then
          table.insert(cards, card)
        end
      end
      if #cards > 0 then
        room:useCard({
          from = player,
          tos = {player},
          card = room:tableRandomPick(cards),
        })
        return true
      end
    end
  end
  return false
end

anguo:addEffect("active", {
  anim_type = "support",
  prompt = "#tj226__anguo",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
  return player:usedSkillTimes(anguo.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
  return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local types = {"equip", "recover", "draw"}
    for i = 3, 1, -1 do
      if doAnguo(target, types[i], player) then
        table.removeOne(types, types[i])
        if target.dead then
          break
        end
      end
    end
    for i = #types, 1, -1 do
      if player.dead then break end
      if doAnguo(player, types[i], player) then
        table.removeOne(types, types[i])
      end
    end
    if #types == 0 and not player.dead and not player:isNude() then
      local cards = room:askToCards(player, {
        min_num = 1,
        max_num = 999,
        include_equip = true,
        prompt = "#tj226__anguo-recast",
        skill_name = anguo.name,
        cancelable = true,
      })
      if #cards > 0 then
        room:recastCard(cards, player, anguo.name)
      end
    end
  end,
})

-- how many of the three branches p would currently get (fewest hand cards / lowest hp & wounded / fewest equips)
local function anguoCount(room, p)
  local n = 0
  if table.every(room.alive_players, function(q) return q:getHandcardNum() >= p:getHandcardNum() end) then n = n + 1 end
  if p:isWounded() and table.every(room.alive_players, function(q) return q.hp >= p.hp end) then n = n + 1 end
  if table.every(room.alive_players, function(q) return #q:getCardIds("e") >= #p:getCardIds("e") end) then n = n + 1 end
  return n
end

-- AI: pick the friend who gets the most branches (I take the rest if I qualify); an enemy only if it gets nothing.
-- The optional recast keeps everything (askToCards inside the effect is forwarded to the cards strategy).
anguo:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local room, me = ai.room, ai.player
    local mine = anguoCount(room, me)
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local n = anguoCount(room, p)
      local v
      if ai:isFriend(p) then
        v = 40 * math.max(n, mine)
      elseif n == 0 then
        v = 30 * mine
      else
        v = -1
      end
      if v > best_v then best, best_v = p, v end
    end
    if not best then return end
    return { {}, { best } }, best_v
  end,
})
anguo:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    -- recast equips in hand whose slot is already filled
    local cards = table.filter(ai:getEnabledCards(), function(id)
      local c = Fk:getCardById(id)
      return c.type == Card.TypeEquip and table.contains(ai.player:getCardIds("h"), id) and
        not ai.player:hasEmptyEquipSlot(c.sub_type)
    end)
    return cards, 0
  end,
})

return anguo
