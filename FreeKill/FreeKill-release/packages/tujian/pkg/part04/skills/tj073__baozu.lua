-- General: tj073__zuzhongyu (族钟毓)  Skill: 保族
-- 第一句改编自 OL 族钟毓〖保族〗(packages/ol/pkg/menfa/skills/baozu.lua, GPL-3.0)；后两句为牌面新增
-- 同族：自己，或武将内部名以 zhongyao/zhonghui/zhongyu/zhongyan 结尾的角色（与本包〖穆荫〗同一种认法）。

local baozu = fk.CreateSkill {
  name = "tj073__baozu",
  tags = { Skill.Family, Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj073__baozu"] = "保族",
  [":tj073__baozu"] = "宗族技，限定技，当同族角色进入濒死状态时，你可以令其横置并回复1点体力，然后你选择一名其他角色，"..
  "其下个判定阶段在【闪电】、【乐不思蜀】和【兵粮寸断】中选择两个并依次进行判定。每个回合结束，你可以失去一个其它技能复原此技能。",

  ["#tj073__baozu-invoke"] = "保族：你可以令 %dest 横置并回复1点体力",
  ["#tj073__baozu-choose"] = "保族：选择一名其他角色，其下个判定阶段从【闪电】【乐不思蜀】【兵粮寸断】中选两个依次判定",
  ["#tj073__baozu-judge"] = "保族：选择两个，依次进行判定",
  ["#tj073__baozu-reset"] = "保族：你可以失去一个其他技能，复原〖保族〗",
  ["@@tj073__baozu"] = "保族",
}

local family = { "zhongyao", "zhonghui", "zhongyu", "zhongyan" }

---@param player Player
---@param target Player
local function isFamily(player, target)
  if player == target then return true end
  for _, g in ipairs({ target.general, target.deputyGeneral }) do
    if g and g ~= "" then
      local name = g:split("__")
      name = name[#name]
      for _, m in ipairs(family) do
        if name:endsWith(m) then return true end
      end
    end
  end
  return false
end

baozu:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(baozu.name) and target.dying and not target.chained and
      isFamily(player, target) and
      player:usedSkillTimes(baozu.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = baozu.name,
      prompt = "#tj073__baozu-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not target.chained then
      target:setChainState(true)
    end
    if not target.dead and target:isWounded() then
      room:recover{
        who = target,
        num = 1,
        recoverBy = player,
        skillName = baozu.name,
      }
    end
    if player.dead then return end
    local others = room:getOtherPlayers(player, false)
    if #others == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = others,
      min_num = 1,
      max_num = 1,
      skill_name = baozu.name,
      prompt = "#tj073__baozu-choose",
      cancelable = false,
    })[1]
    room:addPlayerMark(to, "@@tj073__baozu", 1)
  end,
})

-- 被选的角色：下个判定阶段开始时，三选二并依次判定（效果照对应延时锦囊，不能被无懈可击抵消）
baozu:addEffect(fk.EventPhaseStart, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player.phase == Player.Judge and player:getMark("@@tj073__baozu") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getMark("@@tj073__baozu")
    room:setPlayerMark(player, "@@tj073__baozu", 0)
    local all = { "lightning", "indulgence", "supply_shortage" }
    for _ = 1, n do
      if player.dead then return end
      local chosen = room:askToChoices(player, {
        choices = all,
        min_num = 2,
        max_num = 2,
        skill_name = baozu.name,
        prompt = "#tj073__baozu-judge",
        cancelable = false,
      })
      for _, name in ipairs(all) do
        if player.dead then return end
        if table.contains(chosen, name) then
          if name == "lightning" then
            local judge = { who = player, reason = "lightning", pattern = ".|2~9|spade" }
            room:judge(judge)
            if judge:matchPattern() then
              room:damage{
                to = player,
                damage = 3,
                damageType = fk.ThunderDamage,
                skillName = baozu.name,
              }
            end
          elseif name == "indulgence" then
            local judge = { who = player, reason = "indulgence", pattern = ".|.|^heart" }
            room:judge(judge)
            if judge:matchPattern() then
              player:skip(Player.Play)
            end
          else
            local judge = { who = player, reason = "supply_shortage", pattern = ".|.|^club" }
            room:judge(judge)
            if judge:matchPattern() then
              player:skip(Player.Draw)
            end
          end
        end
      end
    end
  end,
})

-- 每个回合结束：失去一个其他技能来复原
baozu:addEffect(fk.TurnEnd, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(baozu.name) and player:usedSkillTimes(baozu.name, Player.HistoryGame) > 0 and
      #player:getSkillNameList() > 1
  end,
  on_cost = function(self, event, target, player, data)
    local skills = table.filter(player:getSkillNameList(), function(s) return s ~= baozu.name end)
    table.insert(skills, "Cancel")
    local choice = player.room:askToChoice(player, {
      choices = skills,
      skill_name = baozu.name,
      prompt = "#tj073__baozu-reset",
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:handleAddLoseSkills(player, "-" .. event:getCostData(self).choice)
    player:setSkillUseHistory(baozu.name, 0, Player.HistoryGame)
  end,
})

-- AI：只救队友（含自己）；判定惩罚给敌人；被迫选判定时体力≥4选闪电+兵粮，否则选乐+兵粮；不失去技能复原
baozu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isFriend(to)
  end,
})
baozu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local ts = ai:getEnabledTargets()
    local to = table.find(ts, function(p) return ai:isEnemy(p) end)
      or table.find(ts, function(p) return not ai:isFriend(p) end) or ts[1]
    return { to }, 1
  end,
})
baozu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    if ai.data[6] == "#tj073__baozu-judge" then
      if ai.player.hp >= 4 then return { "lightning", "supply_shortage" }, 1 end
      return { "indulgence", "supply_shortage" }, 1
    end
    return { "Cancel" }, 0
  end,
})

return baozu
