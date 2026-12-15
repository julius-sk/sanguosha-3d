-- General: tj355__yanghong (杨弘)  Skill: 间计
-- adapted from tenyear/pkg/tenyear_huicui/skills/jianji.lua

local jianji = fk.CreateSkill {
  name = "tj355__jianji",
}

Fk:loadTranslationTable{
  ["tj355__jianji"] = "间计",
  [":tj355__jianji"] = "出牌阶段限一次，你可以令至多X名相邻的角色各弃置一张牌（X为你的攻击范围），然后其中手牌数最多的角色可以视为对其中的另一名角色使用一张【杀】。",

  ["#tj355__jianji"] = "间计：令至多 %arg 名相邻的角色各弃置一张牌",
  ["#tj355__jianji-choose"] = "间计：选择一名角色，其可以视为使用【杀】",
  ["#tj355__jianji-slash"] = "间计：你可以视为对其中一名角色使用【杀】",
}

jianji:addEffect("active", {
  anim_type = "control",
  prompt = function (self, player)
    return "#tj355__jianji:::"..player:getAttackRange()
  end,
  card_num = 0,
  min_target_num = 1,
  max_target_num = function(self, player)
    return player:getAttackRange()
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(jianji.name, Player.HistoryPhase) == 0 and player:getAttackRange() > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if #selected < player:getAttackRange() and not to_select:isRemoved() then
      if #selected == 0 then
        return true
      else
        for _, p in ipairs(selected) do
          if to_select:getNextAlive() == p or p:getNextAlive() == to_select then
            return true
          end
        end
      end
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.simpleClone(effect.tos)
    room:sortByAction(targets)
    for _, p in ipairs(targets) do
      if not p.dead then
        room:askToDiscard(p, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = jianji.name,
          cancelable = false,
        })
      end
    end
    targets = table.filter(targets, function(p)
      return not p.dead
    end)
    if #targets < 2 then return end
    local tos = table.filter(targets, function(p)
      return table.every(targets, function(q)
        return p:getHandcardNum() >= q:getHandcardNum()
      end)
    end)
    local to = tos[1]
    if #tos > 1 then
      to = room:askToChoosePlayers(player, {
        targets = tos,
        min_num = 1,
        max_num = 1,
        prompt = "#tj355__jianji-choose",
        skill_name = jianji.name,
        cancelable = false,
      })[1]
    end
    room:askToUseVirtualCard(to, {
      name = "slash",
      skill_name = jianji.name,
      prompt = "#tj355__jianji-slash",
      cancelable = true,
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
        exclusive_targets = table.map(targets, Util.IdMapper)
      },
    })
  end,
})

-- AI：枚举合法的相邻目标组：敌人弃一张 +40，友方 -40；之后手牌最多的人若是友方、组里有敌人，+80（友方杀敌），
--     反之敌人最多且组里有友方 -80。挑总分最高且 > 0 的一组。
-- 发动过程中的询问也先找到这里：弃牌/选人交给各自策略；被选中者“视为使用【杀】”只打收益为正的目标。
local function jianjiScore(ai, targets)
  local v, top = 0, nil
  for _, p in ipairs(targets) do
    if ai:isFriend(p) then v = v - 40 else v = v + 40 end
    if not top or p:getHandcardNum() > top:getHandcardNum() then top = p end
  end
  if #targets >= 2 then
    local hasEnemy = table.find(targets, function(p) return not ai:isFriend(p) end) ~= nil
    local hasFriend = table.find(targets, function(p) return ai:isFriend(p) end) ~= nil
    if ai:isFriend(top) and hasEnemy then v = v + 80 end
    if not ai:isFriend(top) and hasFriend then v = v - 80 end
  end
  return v
end

jianji:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] == "virtual_viewas" then
        local slash = Fk:cloneCard("slash")
        slash.skillName = self.skill_name
        local best, best_val = nil, 0
        for _, p in ipairs(ai:getEnabledTargets()) do
          local v = ai:getBenefitOfEvents(function(logic)
            logic:useCard { from = ai.player, tos = { p }, card = slash }
          end)
          if v > best_val then best, best_val = p, v end
        end
        if best then return { {}, { best } }, best_val end
        return nil
      end
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local best, best_val, tried = nil, 0, 0
    for targets in self:searchTargetSelections(ai) do
      tried = tried + 1
      if tried > 60 then break end  -- 攻击范围大时组合很多，看前 60 组就够
      if #targets > 0 then
        local v = jianjiScore(ai, targets)
        if v > best_val then best, best_val = table.simpleClone(targets), v end
      end
    end
    ai:unSelectAllTargets()
    if not best then return nil end
    return { {}, best }, best_val
  end,
})

-- 手牌最多者并列时，由你指定出【杀】的人：优先友方
jianji:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local pick = table.find(targets, function(p) return ai:isFriend(p) end) or targets[1]
    if pick then return { pick }, 1 end
    return {}, 0
  end,
})

return jianji
