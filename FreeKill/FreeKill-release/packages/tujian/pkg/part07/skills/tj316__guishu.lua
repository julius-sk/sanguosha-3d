-- General: 谋卑弥呼 (tj316__moubeimihu) / Skill: 鬼术 (tj316__guishu)
-- 图鉴原创（官方「鬼术」是转化技，文字完全不同）
local guishu = fk.CreateSkill{
  name = "tj316__guishu",
}

Fk:loadTranslationTable{
  ["tj316__guishu"] = "鬼术",
  [":tj316__guishu"] = "每回合各限一次，非卡牌伤害，虚拟牌伤害，转换牌伤害造成时，你可以重铸一张牌：若为黑色/红色，你可以指定一个势力然后随机修改伤害来源/伤害目标为该势力的一个角色。然后若伤害来源或者目标每有一项为你，你摸三张牌。",

  ["#tj316__guishu-recast"] = "鬼术：%arg——你可以重铸一张牌（黑色可改伤害来源，红色可改伤害目标，改为你指定势力的随机一名角色）",
  ["tj316__guishu_nocard"] = "非卡牌伤害",
  ["tj316__guishu_virtual"] = "虚拟牌伤害",
  ["tj316__guishu_converted"] = "转化牌伤害",
  ["#tj316__guishu-from"] = "鬼术：你可以指定一个势力，伤害来源随机改为该势力的一名角色",
  ["#tj316__guishu-to"] = "鬼术：你可以指定一个势力，伤害目标随机改为该势力的一名角色",
}

-- 伤害的类别：nocard 非卡牌 / virtual 没有实体牌的虚拟牌 / converted 转化牌；实体牌本身造成的伤害返回 nil
local function category(data)
  local card = data.card
  if not card then return "nocard" end
  if card:isVirtual() then
    return #card.subcards == 0 and "virtual" or "converted"
  end
  -- 被锁定视为技改过牌名的实体牌也算转化牌
  if Fk:getCardById(card.id, true).name ~= card.name then return "converted" end
  return nil
end

guishu:addEffect(fk.DamageCaused, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(guishu.name) or player:isNude() then return end
    local c = category(data)
    return c ~= nil and player:getMark("tj316__guishu_" .. c .. "-turn") == 0
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToCards(player, {
      min_num = 1, max_num = 1, include_equip = true,
      skill_name = guishu.name,
      prompt = "#tj316__guishu-recast:::tj316__guishu_" .. category(data),
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj316__guishu_" .. category(data) .. "-turn", 1)
    local id = event:getCostData(self).cards[1]
    local color = Fk:getCardById(id).color
    room:recastCard({ id }, player, guishu.name)
    if player.dead then return end
    if color == Card.Black or color == Card.Red then
      local kingdoms = {}
      for _, p in ipairs(room.alive_players) do
        table.insertIfNeed(kingdoms, p.kingdom)
      end
      table.insert(kingdoms, "Cancel")
      local choice = room:askToChoice(player, {
        choices = kingdoms,
        skill_name = guishu.name,
        prompt = color == Card.Black and "#tj316__guishu-from" or "#tj316__guishu-to",
      })
      if choice ~= "Cancel" then
        local p = table.random(table.filter(room.alive_players, function(q) return q.kingdom == choice end))
        if p then
          if color == Card.Black then
            data.from = p
          else
            data.to = p
          end
          room:doIndicate(player, { p })
        end
      end
    end
    local n = (data.from == player and 1 or 0) + (data.to == player and 1 or 0)
    if n > 0 and not player.dead then
      player:drawCards(3 * n, guishu.name)
    end
  end,
})

-- AI (batch3): recast the cheapest card each time (free cycling); prefer red when the damage hits a friend and some
-- kingdom consists only of enemies (redirect the target there), black when a kingdom is only us (source -> draw 3).
local function guishuKingdoms(ai)
  local onlyEnemy, onlyMe = {}, {}
  local map = {}
  for _, p in ipairs(ai.room.alive_players) do
    map[p.kingdom] = map[p.kingdom] or {}
    table.insert(map[p.kingdom], p)
  end
  for k, ps in pairs(map) do
    if table.every(ps, function(p) return ai:isEnemy(p) end) then table.insert(onlyEnemy, k) end
    if #ps == 1 and ps[1] == ai.player then table.insert(onlyMe, k) end
  end
  return onlyEnemy, onlyMe
end
local function guishuDamage(ai)
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
  return e and e.data
end
guishu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 then return {}, 0 end
    local onlyEnemy, onlyMe = guishuKingdoms(ai)
    local dmg = guishuDamage(ai)
    local want
    if dmg and dmg.to and ai:isFriend(dmg.to) and #onlyEnemy > 0 then want = Card.Red
    elseif #onlyMe > 0 then want = Card.Black end
    if want then
      for _, id in ipairs(cards) do
        if Fk:getCardById(id).color == want then return { id }, 1 end
      end
    end
    return { cards[1] }, 1
  end,
})
guishu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local onlyEnemy, onlyMe = guishuKingdoms(ai)
    local list = ai.data[6] == "#tj316__guishu-from" and onlyMe or onlyEnemy
    if ai.data[6] ~= "#tj316__guishu-from" then
      local dmg = guishuDamage(ai)
      if not (dmg and dmg.to and ai:isFriend(dmg.to)) then list = {} end
    end
    for _, k in ipairs(list) do
      if table.contains(choices, k) then return { k }, 1 end
    end
    return { "Cancel" }, 0
  end,
})

return guishu
