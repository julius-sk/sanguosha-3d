-- 谋糜竺 (tj147__moumizhu) / 资援 (tj147__ziyuan)
-- adapted from ol/pkg/xinghe/skills/ziyuan.lua (FreeKill community package, GPL-3.0)

local tj147__ziyuan = fk.CreateSkill{
  name = "tj147__ziyuan",
}

Fk:loadTranslationTable{
  ["tj147__ziyuan"] = "资援",
  [":tj147__ziyuan"] = "出牌阶段限一次，你可以将任意张手牌交给一名其他角色：若点数之和大于等于13，你选择你或其回复一点体力；若点数之和小于等于13，则你们各摸一张牌。",

  ["#tj147__ziyuan"] = "资援：将任意张手牌交给一名其他角色（点数和≥13：你或其回复1点体力；≤13：你们各摸一张牌）",
  ["#tj147__ziyuan-recover"] = "资援：令你或 %dest 回复1点体力",
}

tj147__ziyuan:addEffect("active", {
  anim_type = "support",
  prompt = "#tj147__ziyuan",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj147__ziyuan.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local num = 0
    for _, id in ipairs(effect.cards) do
      num = num + Fk:getCardById(id).number
    end
    room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, tj147__ziyuan.name, nil, false, player)
    if num >= 13 and not player.dead then
      local targets = table.filter({ player, target }, function(p)
        return not p.dead and p:isWounded()
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = 1,
          prompt = "#tj147__ziyuan-recover::" .. target.id,
          skill_name = tj147__ziyuan.name,
          cancelable = false,
        })
        if #to > 0 then
          room:recover{
            who = to[1],
            num = 1,
            recoverBy = player,
            skillName = tj147__ziyuan.name,
          }
        end
      end
    end
    if num <= 13 then
      if not player.dead then
        player:drawCards(1, tj147__ziyuan.name)
      end
      if not target.dead then
        target:drawCards(1, tj147__ziyuan.name)
      end
    end
  end,
})

-- AI：只给队友。在不值钱的手牌（不含桃、闪这类，keep_value < 5）里：
--   1) 能凑出点数和恰好 13（至多 3 张）就交——回复 1 点且双方各摸一张；
--   2) 否则若自己或该队友受伤，用至多 3 张凑到 ≥13 换 1 点回复；
--   3) 否则交 1 张最不值钱的牌——自己摸回一张，队友净得两张。
local function ziyuanPlan(ai)
  local player = ai.player
  local friend
  for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
    if ai:isFriend(p) and (not friend or (p:isWounded() and not friend:isWounded()) or
      (p:isWounded() == friend:isWounded() and p:getHandcardNum() < friend:getHandcardNum())) then
      friend = p
    end
  end
  if not friend then return nil end
  local cards = table.filter(player:getCardIds("h"), function(id)
    return ai:getCardValue(id, "keep_value") < 5
  end)
  if #cards == 0 then return nil end
  ai:sortCards(cards, "keep_value")
  cards = table.slice(cards, 1, math.min(#cards, 6) + 1)
  local num = function(id) return Fk:getCardById(id).number end
  -- 1) exactly 13
  for i = 1, #cards do
    if num(cards[i]) == 13 then return { { cards[i] }, { friend } }, 150 end
    for j = i + 1, #cards do
      local s = num(cards[i]) + num(cards[j])
      if s == 13 then return { { cards[i], cards[j] }, { friend } }, 140 end
      for k = j + 1, #cards do
        if s + num(cards[k]) == 13 then return { { cards[i], cards[j], cards[k] }, { friend } }, 130 end
      end
    end
  end
  -- 2) ≥13 for a recover
  if player:isWounded() or friend:isWounded() then
    local big = table.simpleClone(cards)
    table.sort(big, function(a, b) return num(a) > num(b) end)
    local pick, s = {}, 0
    for _, id in ipairs(big) do
      if s >= 13 or #pick >= 3 then break end
      table.insert(pick, id)
      s = s + num(id)
    end
    if s >= 13 then return { pick, { friend } }, 100 end
  end
  -- 3) one cheap card: both draw
  return { { cards[1] }, { friend } }, 40
end

tj147__ziyuan:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    return ziyuanPlan(ai)
  end,
})

-- 回复给体力较低的一方（同等时给自己）
tj147__ziyuan:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p.hp < best.hp or (p.hp == best.hp and p == ai.player)) then best = p end
    end
    best = best or ai:getEnabledTargets()[1]
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj147__ziyuan
