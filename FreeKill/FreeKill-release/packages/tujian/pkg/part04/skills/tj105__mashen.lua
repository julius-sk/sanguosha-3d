-- General: tj105__moumachao (谋马超)  Skill: 马神
-- 原创技能（无官方对应）。
-- 「此回合你视为装备该坐骑牌」只实现距离效果：每弃置一张进攻坐骑，本回合你计算与其他角色的距离-1；
-- 每弃置一张防御坐骑，本回合其他角色计算与你的距离+1。

local mashen = fk.CreateSkill {
  name = "tj105__mashen",
}

Fk:loadTranslationTable{
  ["tj105__mashen"] = "马神",
  [":tj105__mashen"] = "你可以弃置一名角色装备区里的一张进攻/防御坐骑牌，此回合你视为装备该坐骑牌，然后你视为使用或打出一张【杀】/【闪】。",

  ["#tj105__mashen"] = "马神：弃置场上一张进攻坐骑视为使用或打出【杀】，或弃置一张防御坐骑视为使用或打出【闪】",
  ["#tj105__mashen-choose"] = "马神：弃置一名角色装备区里的一张%arg",
  ["tj105__offensive"] = "进攻坐骑牌",
  ["tj105__defensive"] = "防御坐骑牌",
  ["@tj105__mashen_off-turn"] = "马神 -",
  ["@tj105__mashen_def-turn"] = "马神 +",
}

---@param p Player
---@param sub integer
---@return integer[]
local function horses(p, sub)
  return table.filter(p:getCardIds("e"), function(id)
    return Fk:getCardById(id).sub_type == sub
  end)
end

local function subOf(name)
  return name == "slash" and Card.SubtypeOffensiveRide or Card.SubtypeDefensiveRide
end

---@param player Player
---@param name string
local function available(player, name)
  return table.find(Fk:currentRoom().alive_players, function(p)
    return #horses(p, subOf(name)) > 0
  end) ~= nil
end

mashen:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "slash,jink",
  prompt = "#tj105__mashen",
  interaction = function(self, player)
    local names = table.filter({ "slash", "jink" }, function(n) return available(player, n) end)
    names = player:getViewAsCardNames(mashen.name, names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = { "slash", "jink" } }
  end,
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    local name = self.interaction.data
    if not name or not available(player, name) then return end
    local card = Fk:cloneCard(name)
    card.skillName = mashen.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    local sub = subOf(use.card.trueName)
    local targets = table.filter(room.alive_players, function(p) return #horses(p, sub) > 0 end)
    if #targets == 0 then return "" end
    local to = targets[1]
    if #targets > 1 then
      to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        skill_name = mashen.name,
        prompt = "#tj105__mashen-choose:::" .. (sub == Card.SubtypeOffensiveRide and "tj105__offensive" or "tj105__defensive"),
        cancelable = false,
      })[1]
    end
    local ids = horses(to, sub)
    local id = ids[1]
    if #ids > 1 then
      id = room:askToChooseCard(player, {
        target = to,
        flag = { card_data = { { to.general, ids } } },
        skill_name = mashen.name,
      })
    end
    room:throwCard(id, mashen.name, to, player)
    if not player.dead then
      room:addPlayerMark(player, sub == Card.SubtypeOffensiveRide and "@tj105__mashen_off-turn" or "@tj105__mashen_def-turn", 1)
    end
  end,
  enabled_at_play = function(self, player)
    return available(player, "slash")
  end,
  enabled_at_response = function(self, player, response)
    return available(player, "slash") or available(player, "jink")
  end,
})

mashen:addEffect("distance", {
  correct_func = function(self, from, to)
    return to:getMark("@tj105__mashen_def-turn") - from:getMark("@tj105__mashen_off-turn")
  end,
})

-- AI：出牌阶段只在敌人有进攻坐骑时当【杀】用（弃敌人的马）；响应时交给引擎默认；选马的主人优先敌人，其次非队友
mashen:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    if not table.find(ai.room.alive_players, function(p)
      return ai:isEnemy(p) and #horses(p, Card.SubtypeOffensiveRide) > 0
    end) then return nil end
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not (spec and table.contains(spec.choices or {}, "slash")) then return nil end
    ai.handler:update("Interaction", "1", "update", "slash")
    local card = ai:getSelectedCard()
    if not card then return nil end
    local best, best_val = nil, 0
    for targets in self:searchTargetSelections(ai) do
      if #targets > 0 then
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = targets, card = card }
        end)
        if v > best_val then best, best_val = { {}, targets, "slash" }, v end
      end
    end
    ai:unSelectAllTargets()
    return best, best_val
  end,
})
mashen:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local ts = ai:getEnabledTargets()
    local to = table.find(ts, function(p) return ai:isEnemy(p) end)
      or table.find(ts, function(p) return not ai:isFriend(p) end) or ts[1]
    return to and { to } or {}, 1
  end,
})

return mashen
