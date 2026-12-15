-- General: 谋张让 (tj305__mouzhangrang) / Skill: 乱政 (tj305__luanzheng)
-- original。读法（见 status.json notes）：
-- * “单目标牌”= 此次使用实际只指定了一个目标（用户裁定：按实际目标数）。
-- * “令此牌无效”= 此牌对所有角色无效（同 界诸葛亮·破谋 的裁定）。
-- * ①：此牌结算结束后，原目标对原使用者使用此牌（实体牌仍在处理区就用实体牌，否则用同名虚拟牌；不受距离、次数限制）。
-- * ②：此牌结算结束后，你获得此牌（仍在处理区的实体牌）。
local luanzheng = fk.CreateSkill{
  name = "tj305__luanzheng",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj305__luanzheng"] = "乱政",
  [":tj305__luanzheng"] = "转换技 ①当有角色使用有点数的单目标牌指定其他角色为目标时，你可以重铸一张相同点数的牌令此牌无效，然后令此牌的目标对此牌的使用者使用此牌；②当有角色使用有点数的单目标牌指定自己为目标时，你可以重铸两张点数的平均数为此牌点数的牌令此牌无效，然后你获得此牌。",

  ["#tj305__luanzheng-yang"] = "乱政：你可以重铸一张点数为%arg的牌，令 %src 对 %dest 使用的%arg2无效，然后由 %dest 对 %src 使用之",
  ["#tj305__luanzheng-yin1"] = "乱政：你可以重铸两张点数平均为%arg的牌，令%arg2无效并获得之（先选第一张）",
  ["#tj305__luanzheng-yin2"] = "乱政：再选一张点数为%arg的牌",
  ["#tj305__luanzheng-sub"] = "乱政：你对 %dest 使用%arg，请选择副目标",
}

local function numberedSingle(data)
  return data.card.number and data.card.number > 0 and #data.use.tos == 1 and data.firstTarget
end

luanzheng:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(luanzheng.name) or not numberedSingle(data) or player:isNude() then return false end
    local yang = player:getSwitchSkillState(luanzheng.name, false) == fk.SwitchYang
    if yang then
      return data.to ~= data.from and table.find(player:getCardIds("he"), function(id)
        return Fk:getCardById(id).number == data.card.number
      end) ~= nil
    else
      return data.to == data.from and #player:getCardIds("he") >= 2
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local n = data.card.number
    local yang = player:getSwitchSkillState(luanzheng.name, false) == fk.SwitchYang
    if yang then
      local ids = table.filter(player:getCardIds("he"), function(id) return Fk:getCardById(id).number == n end)
      local cards = room:askToCards(player, {
        min_num = 1, max_num = 1, include_equip = true,
        pattern = tostring(Exppattern{ id = ids }),
        skill_name = luanzheng.name,
        prompt = "#tj305__luanzheng-yang:" .. data.from.id .. ":" .. data.to.id .. ":" .. n .. ":" .. data.card:toLogString(),
        cancelable = true,
      })
      if #cards == 1 then
        event:setCostData(self, { cards = cards, yang = true })
        return true
      end
    else
      local all = player:getCardIds("he")
      local function partnerOf(id)
        local need = 2 * n - Fk:getCardById(id).number
        return table.filter(all, function(j) return j ~= id and Fk:getCardById(j).number == need end)
      end
      local first = table.filter(all, function(id) return #partnerOf(id) > 0 end)
      if #first == 0 then return false end
      local c1 = room:askToCards(player, {
        min_num = 1, max_num = 1, include_equip = true,
        pattern = tostring(Exppattern{ id = first }),
        skill_name = luanzheng.name,
        prompt = "#tj305__luanzheng-yin1:::" .. n .. ":" .. data.card:toLogString(),
        cancelable = true,
      })
      if #c1 == 0 then return false end
      local second = partnerOf(c1[1])
      local c2 = room:askToCards(player, {
        min_num = 1, max_num = 1, include_equip = true,
        pattern = tostring(Exppattern{ id = second }),
        skill_name = luanzheng.name,
        prompt = "#tj305__luanzheng-yin2:::" .. (2 * n - Fk:getCardById(c1[1]).number),
        cancelable = true,
      })
      if #c2 == 0 then return false end
      event:setCostData(self, { cards = { c1[1], c2[1] }, yang = false })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    room:recastCard(cost.cards, player, luanzheng.name)
    data.use.nullifiedTargets = table.simpleClone(room.players)
    -- 引擎在指定目标事件后会用 AimData.extra_data 覆盖使用事件的 extra_data，所以两边用同一张表
    data.extra_data = data.extra_data or data.use.extra_data or {}
    data.use.extra_data = data.extra_data
    data.extra_data.tj305__luanzheng = {
      zhangrang = player.id,
      yang = cost.yang,
      from = data.from.id,
      to = data.to.id,
    }
  end,
})

luanzheng:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    local info = data.extra_data and data.extra_data.tj305__luanzheng
    return info and info.zhangrang == player.id
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local info = data.extra_data.tj305__luanzheng
    data.extra_data.tj305__luanzheng = nil
    local ids = Card:getIdList(data.card)
    local inProcessing = #ids > 0 and table.every(ids, function(id) return room:getCardArea(id) == Card.Processing end)
    if info.yang then
      local user = room:getPlayerById(info.to)
      local victim = room:getPlayerById(info.from)
      if user.dead or victim.dead then return end
      local c = Fk:cloneCard(data.card.name, data.card.suit, data.card.number)
      if inProcessing then c:addSubcards(ids) end
      c.skillName = luanzheng.name
      if user:prohibitUse(c) or user:isProhibited(victim, c) then return end
      local tos = { victim }
      -- 带副目标的牌（【借刀杀人】）：牌的 on_use 把 tos 按「目标, 副目标」两两拆开，只给一个目标会让副目标变成空表而报错。
      -- 读法：由新的使用者另选一名合法副目标；原使用者不能成为此牌目标（如没有武器）或没有合法副目标时，此牌不使用。
      if c.skill:getMinTargetNum(user) == 2 then
        local skill = c:getSkill(user) or c.skill
        local ex = { bypass_times = true, bypass_distances = true }
        if not skill:modTargetFilter(user, victim, {}, c, ex) then return end
        local subs = table.filter(room:getOtherPlayers(victim, false), function(p)
          return skill:targetFilter(user, p, { victim }, {}, c, ex)
        end)
        if #subs == 0 then return end
        local sub = room:askToChoosePlayers(user, {
          targets = subs, min_num = 1, max_num = 1, cancelable = false,
          prompt = "#tj305__luanzheng-sub::" .. victim.id .. ":" .. c:toLogString(),
          skill_name = luanzheng.name,
        })[1] or subs[1]
        table.insert(tos, sub)
      end
      room:useCard{ from = user, tos = tos, card = c, extraUse = true }
    else
      if not player.dead and inProcessing then
        room:obtainCard(player, ids, true, fk.ReasonPrey, player, luanzheng.name)
      end
    end
  end,
})

-- AI：阳——敌人对友方使用单目标牌时重铸同点数牌，令此牌无效并由友方反用回去；阴——敌人对自己使用时令其无效并获得之。
-- 使用者与目标取自正在结算的使用事件。
local function luanzhengWant(ai)
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
  if not e then return false end
  local use = e.data
  local to = use.tos and use.tos[1]
  if not (use.from and ai:isEnemy(use.from)) then return false end
  if to == use.from then return true end
  return to ~= nil and ai:isFriend(to)
end
luanzheng:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 or not luanzhengWant(ai) then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
luanzheng:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local tos = ai:getEnabledTargets()
    local e = table.find(tos, function(p) return ai:isEnemy(p) end)
    return { e or tos[1] }, 1
  end,
})

return luanzheng
