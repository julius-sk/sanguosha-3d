-- General: tj255__tengfanglan (滕芳兰)  Skill: tj255__luochong (落宠)
-- adapted from tenyear/tenyear_huicui/skills/luochong.lua
local luochong = fk.CreateSkill{
  name = "tj255__luochong",
}

Fk:loadTranslationTable{
  ["tj255__luochong"] = "落宠",
  [":tj255__luochong"] = "每轮开始时，你可弃置任意名角色区域内共计至多4张牌并可重铸至多等量张牌。若你弃置了同一名角色区域内超过两张牌，则你可重铸牌数-1。",

  ["#tj255__luochong-choose"] = "落宠：你可以依次选择角色，弃置其区域内的牌（共计至多4张，还剩%arg张）",
  ["#tj255__luochong-discard"] = "落宠：弃置 %dest 区域内至多%arg张牌",
  ["#tj255__luochong-recast"] = "落宠：你可以重铸至多%arg张牌",
}

local function askTarget(player, n)
  local room = player.room
  local targets = table.filter(room.alive_players, function(p)
    return not p:isAllNude()
  end)
  if #targets == 0 then return {} end
  return room:askToChoosePlayers(player, {
    targets = targets,
    min_num = 1,
    max_num = 1,
    prompt = "#tj255__luochong-choose:::" .. n,
    skill_name = luochong.name,
    cancelable = true,
  })
end

luochong:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(luochong.name) and
      table.find(player.room.alive_players, function(p)
        return not p:isAllNude()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local tos = askTarget(player, 4)
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 4
    local to = event:getCostData(self).tos[1]
    local record = {}
    local total = 0
    while to do
      local cards
      if to == player then
        cards = table.filter(player:getCardIds("hej"), function(id)
          return not player:prohibitDiscard(id)
        end)
        if #cards > 0 then
          cards = room:askToCards(player, {
            min_num = 1,
            max_num = n,
            include_equip = true,
            skill_name = luochong.name,
            pattern = tostring(Exppattern{ id = cards }),
            prompt = "#tj255__luochong-discard::" .. player.id .. ":" .. n,
            cancelable = false,
            expand_pile = player:getCardIds("j"),
          })
        end
      else
        cards = room:askToChooseCards(player, {
          target = to,
          min = 1,
          max = n,
          flag = "hej",
          skill_name = luochong.name,
          prompt = "#tj255__luochong-discard::" .. to.id .. ":" .. n,
        })
      end
      if #cards > 0 then
        room:throwCard(cards, luochong.name, to, player)
        record[to.id] = (record[to.id] or 0) + #cards
        total = total + #cards
        n = n - #cards
      end
      if n <= 0 or player.dead or #cards == 0 then break end
      to = askTarget(player, n)[1]
    end
    if player.dead or total == 0 then return end
    for _, value in pairs(record) do
      if value > 2 then
        total = total - 1
        break
      end
    end
    if total > 0 and not player:isNude() then
      local cards = room:askToCards(player, {
        min_num = 1,
        max_num = total,
        include_equip = true,
        skill_name = luochong.name,
        prompt = "#tj255__luochong-recast:::" .. total,
        cancelable = true,
      })
      if #cards > 0 then
        room:recastCard(cards, player, luochong.name)
      end
    end
  end,
})

-- 选人：牌最多的敌人；自己/只剩判定区牌的友方仅在有判定牌时选
luochong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_v = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = 0
      if ai:isEnemy(p) then
        v = #p:getCardIds("he")
      elseif p == ai.player or #p:getCardIds("he") == 0 then
        v = 2 * #p:getCardIds("j")
      end
      if v > best_v then best, best_v = p, v end
    end
    if not best then return {}, 0 end
    return { best }, best_v
  end,
})

-- 选自己的牌：弃自己的牌时先弃判定区；重铸时只重铸留着用处不大的手牌
local luochong_keep = { peach = true, analeptic = true, nullification = true, ex_nihilo = true }
luochong:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local player, cards = ai.player, ai:getEnabledCards()
    if (ai.data[2] or ""):startsWith("#tj255__luochong-discard") then
      local judge = table.filter(cards, function(id) return table.contains(player:getCardIds("j"), id) end)
      if #judge > 0 then return table.slice(judge, 1, data.num + 1), 1 end
      ai:sortCards(cards, "keep_value")
      return { cards[1] }, 0
    end
    local pick, kept = {}, {}
    ai:sortCards(cards, "keep_value")
    for _, id in ipairs(cards) do
      local c = Fk:getCardById(id)
      local name = c.trueName
      if #pick < data.num and table.contains(player:getCardIds("h"), id) and not luochong_keep[name] and
        ((name ~= "jink" and name ~= "slash") or kept[name]) then
        table.insert(pick, id)
      elseif name == "jink" or name == "slash" then
        kept[name] = true
      end
    end
    return pick, #pick
  end,
})

return luochong
