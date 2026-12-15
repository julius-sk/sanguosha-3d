-- General: tj136__mouxiahoushi (谋夏侯氏)  Skill: 燕语
-- original

local yanyu = fk.CreateSkill {
  name = "tj136__yanyu",
}

Fk:loadTranslationTable{
  ["tj136__yanyu"] = "燕语",
  [":tj136__yanyu"] = "出牌阶段限两次，你可以重铸一张【杀】然后令一名其他角色摸三张牌，若这三张牌的类型或花色均不同，其可以使用一张基本牌并可以额外指定你为目标。",

  ["#tj136__yanyu"] = "燕语：重铸一张【杀】，令一名其他角色摸三张牌",
  ["#tj136__yanyu-use"] = "燕语：你可以使用一张基本牌（可以额外指定 %src 为目标）",
  ["#tj136__yanyu-extra"] = "燕语：是否额外指定 %src 为%arg的目标？",
}

yanyu:addEffect("active", {
  anim_type = "support",
  prompt = "#tj136__yanyu",
  card_num = 1,
  target_num = 1,
  times = function(self, player)
    return player.phase == Player.Play and 2 - player:usedSkillTimes(yanyu.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(yanyu.name, Player.HistoryPhase) < 2
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).trueName == "slash"
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:recastCard(effect.cards, player, yanyu.name)
    if target.dead then return end
    local ids = target:drawCards(3, yanyu.name)
    if #ids ~= 3 or target.dead then return end
    local types, suits = {}, {}
    for _, id in ipairs(ids) do
      local c = Fk:getCardById(id)
      table.insertIfNeed(types, c.type)
      table.insertIfNeed(suits, c.suit)
    end
    if #types < 3 and #suits < 3 then return end
    local use = room:askToUseRealCard(target, {
      pattern = ".|.|.|.|.|basic",
      skill_name = yanyu.name,
      prompt = "#tj136__yanyu-use:" .. player.id,
      cancelable = true,
      skip = true,
    })
    if not use then return end
    if not player.dead and not table.contains(use.tos, player) and not target:isProhibited(player, use.card) and
      use.card.skill:modTargetFilter(target, player, {}, use.card, { bypass_distances = true, bypass_times = true }) and
      room:askToSkillInvoke(target, {
        skill_name = yanyu.name,
        prompt = "#tj136__yanyu-extra:" .. player.id .. "::" .. use.card:toLogString(),
      }) then
      table.insert(use.tos, player)
      room:sortByAction(use.tos)
    end
    room:useCard(use)
  end,
})

-- 重铸一张【杀】让手牌最少的友方摸三张（本阶段已出过杀或手里杀 >= 2 时才用，避免丢掉唯一的杀）
yanyu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local slashes = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName == "slash" end)
    if #slashes == 0 then return nil end
    local canSlash = table.find(slashes, function(id) return player:canUse(Fk:getCardById(id)) end)
    if canSlash and #slashes < 2 then return nil end
    local best
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      if ai:isFriend(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return nil end
    return { { slashes[1] }, { best } }, 150
  end,
})
-- 被燕语给牌的角色：额外指定燕语发动者为目标，仅当发动者是敌人
yanyu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local src = ai.room:getPlayerById(tonumber((ai.data[2] or ""):split(":")[2] or ""))
    return src ~= nil and ai:isEnemy(src)
  end,
})

return yanyu
