-- General: tj328__nanhualaoxian (南华老仙)  Skill: 尊道
-- 原创技能（无官方对应）；改判写法参考 ol/pkg/ol_ex/skills/guidao.lua (FreeKill community package, GPL-3.0)

local zundao = fk.CreateSkill {
  name = "tj328__zundao",
}

Fk:loadTranslationTable{
  ["tj328__zundao"] = "尊道",
  [":tj328__zundao"] = "当你的判定牌生效前，你可以选择至多两名有牌的角色，令这些角色各弃置一张牌，然后你选择其中一张代替此判定牌。",

  ["#tj328__zundao-choose"] = "尊道：你可以令至多两名有牌的角色各弃置一张牌，然后选择其中一张代替 %arg 的判定牌",
  ["#tj328__zundao-discard"] = "尊道：请弃置一张牌（%src 将选择其中一张代替判定牌）",
  ["#tj328__zundao-card"] = "尊道：选择一张牌代替判定牌",
}

zundao:addEffect(fk.AskForRetrial, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zundao.name) and
      table.find(player.room.alive_players, function(p) return not p:isNude() end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = table.filter(room.alive_players, function(p) return not p:isNude() end),
      min_num = 1,
      max_num = 2,
      prompt = "#tj328__zundao-choose:::" .. data.reason,
      skill_name = zundao.name,
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = {}
    for _, p in ipairs(event:getCostData(self).tos) do
      if not p.dead and not p:isNude() then
        local cards = room:askToDiscard(p, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = zundao.name,
          cancelable = false,
          prompt = "#tj328__zundao-discard:" .. player.id,
        })
        for _, id in ipairs(cards) do
          if room:getCardArea(id) == Card.DiscardPile then
            table.insert(ids, id)
          end
        end
      end
    end
    if #ids == 0 or player.dead then return end
    local id = ids[1]
    if #ids > 1 then
      id = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = zundao.name,
        pattern = tostring(Exppattern{ id = ids }),
        prompt = "#tj328__zundao-card",
        expand_pile = ids,
        cancelable = false,
      })[1] or ids[1]
    end
    room:changeJudge{
      card = Fk:getCardById(id),
      player = player,
      data = data,
      skillName = zundao.name,
    }
  end,
})

-- 判定结果对判定者不利（闪电/宣化命中、乐不思蜀/兵粮寸断生效）时才改判。
local BAD_WHEN_MATCH = { lightning = true, indulgence = true, supply_shortage = true }
local function judgeOf(ai)
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Judge, true)
  return e and e.data
end
-- 这张牌作判定牌时是否命中 pattern（"good"）
local function hits(judge, card)
  local res
  for pat, r in pairs(judge.pattern) do
    if pat ~= "else" and Exppattern:Parse(pat):match(card) then res = r break end
  end
  res = res or judge.pattern["else"] or {}
  return table.contains(res, "good")
end
local function isFix(judge, id)
  return not hits(judge, Fk:getCardById(id))
end
zundao:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local judge = judgeOf(ai)
    if not (judge and judge.card and BAD_WHEN_MATCH[judge.reason] and hits(judge, judge.card)) then return {}, 0 end
    local targets = ai:getEnabledTargets()
    local ret = {}
    if table.contains(targets, ai.player) and table.find(ai.player:getCardIds("he"), function(id) return isFix(judge, id) end) then
      table.insert(ret, ai.player)
    end
    for _, p in ipairs(targets) do
      if #ret < 2 and ai:isEnemy(p) then table.insert(ret, p) end
    end
    if #ret == 0 then return {}, 0 end
    return ret, 1
  end,
})
-- 被要求弃牌（南华自己或被选中的角色）：判定者是友方就弃能改好的牌，敌方就弃改不好的牌；同类里弃最便宜的
zundao:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local judge = judgeOf(ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    ai:sortCards(cards, "keep_value")
    if judge and judge.who then
      local wantFix = ai:isFriend(judge.who)
      local pick = table.find(cards, function(id) return isFix(judge, id) == wantFix end)
      if pick then return { pick }, 1 end
    end
    return { cards[1] }, 1
  end,
})
-- 从弃出的牌里选一张改判：能改好的优先
zundao:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local judge = judgeOf(ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil end
    local pick = judge and table.find(cards, function(id) return isFix(judge, id) end)
    return { pick or cards[1] }, 1
  end,
})

return zundao
