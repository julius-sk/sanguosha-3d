-- General: 马云騄 (tj145__mayunlu)
-- Skill: 唤君 (tj145__huanjun)
-- original

local huanjun = fk.CreateSkill{
  name = "tj145__huanjun",
}

Fk:loadTranslationTable{
  ["tj145__huanjun"] = "唤君",
  [":tj145__huanjun"] = "当你受到伤害后，你计算与其他角色的距离-1。你可以让一名未被此法选择过的角色从下面技能中获得并移除一个直到其下个回合结束：“龙魂”“铁骑”“潜袭”。",

  ["@tj145__huanjun"] = "唤君 距离-",
  ["#tj145__huanjun-choose"] = "唤君：你可以令一名未被选择过的角色获得一个技能直到其下个回合结束",
  ["#tj145__huanjun-skill"] = "唤君：选择获得一个技能，直到你的下个回合结束",
}

-- skill pool: each slot lists candidate skill names, the first one that exists in the engine is used
local pool = {
  { "longhun" },
  { "tieqi", "ex__tieji" },
  { "qianxi" },
}

---@param player Player
---@return string[]
local function remaining(player)
  local removed = player:getTableMark("tj145__huanjun_removed")
  local ret = {}
  for i, names in ipairs(pool) do
    if not table.contains(removed, i) then
      for _, name in ipairs(names) do
        if Fk.skills[name] then
          table.insert(ret, name)
          break
        end
      end
    end
  end
  return ret
end

---@param name string
local function slotOf(name)
  for i, names in ipairs(pool) do
    if table.contains(names, name) then return i end
  end
end

huanjun:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:addPlayerMark(player, "@tj145__huanjun", 1)
    local skills = remaining(player)
    if #skills == 0 then return end
    local chosen = player:getTableMark("tj145__huanjun_chosen")
    local targets = table.filter(room.alive_players, function(p)
      return not table.contains(chosen, p.id)
    end)
    if #targets == 0 then return end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = huanjun.name,
      prompt = "#tj145__huanjun-choose",
      cancelable = true,
    })
    if #tos == 0 then return end
    local to = tos[1]
    room:addTableMark(player, "tj145__huanjun_chosen", to.id)
    local choice = room:askToChoice(to, {
      choices = skills,
      skill_name = huanjun.name,
      prompt = "#tj145__huanjun-skill",
      detailed = true,
    })
    room:addTableMark(player, "tj145__huanjun_removed", slotOf(choice))
    if not to:hasSkill(choice, true) then
      room:handleAddLoseSkills(to, choice, nil, true, false)
      -- {skill, turns started since gaining}; removed at the end of the holder's next own turn
      room:addTableMark(to, "tj145__huanjun_skills", choice)
    end
  end,
})

huanjun:addEffect("distance", {
  correct_func = function(self, from, to)
    return -from:getMark("@tj145__huanjun")
  end,
})

-- mark the granted skills as "live" once the holder's next turn starts, and remove them at that turn's end
huanjun:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("tj145__huanjun_skills") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj145__huanjun_expire", player:getTableMark("tj145__huanjun_skills"))
  end,
})

huanjun:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getTableMark("tj145__huanjun_expire") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    local skills = player:getTableMark("tj145__huanjun_expire")
    local all = player:getTableMark("tj145__huanjun_skills")
    for _, s in ipairs(skills) do
      table.removeOne(all, s)
    end
    room:setPlayerMark(player, "tj145__huanjun_expire", 0)
    room:setPlayerMark(player, "tj145__huanjun_skills", #all > 0 and all or 0)
    room:handleAddLoseSkills(player, "-"..table.concat(skills, "|-"), nil, true, false)
  end,
})

-- AI：只选队友，先自己，再选手牌最多的队友（更可能出【杀】）。
-- 获得技能的一方：铁骑（有 AI，自己的【杀】更难被闪）> 龙魂 > 潜袭。
huanjun:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if p == ai.player then return { p }, 1 end
      if ai:isFriend(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

huanjun:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    for _, name in ipairs({ "tieqi", "ex__tieji", "longhun", "qianxi" }) do
      if table.contains(choices, name) then return { name }, 1 end
    end
    return { choices[1] }, 1
  end,
})

return huanjun
