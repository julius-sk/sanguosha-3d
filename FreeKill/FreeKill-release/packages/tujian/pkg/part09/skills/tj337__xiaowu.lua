-- General: 来莺儿 (tj337__laiyinger) / Skill: 绡舞
-- adapted from tenyear/pkg/tenyear_huicui/skills/xiaowu.lua
local xiaowu = fk.CreateSkill {
  name = "tj337__xiaowu",
}

Fk:loadTranslationTable{
  ["tj337__xiaowu"] = "绡舞",
  [":tj337__xiaowu"] = "出牌阶段限一次，你可以从你的上家或下家起选择任意名相邻座位的其他角色，令这些角色依次选择一项：1.令你摸一张牌；2.摸一张牌。选择完成后，你获得X个\"沙“标记（X为选择选项1的角色数的一半，向上取整），若选择选项2的角色数较多，你对选择选项2的角色各造成1点伤害。",

  ["#tj337__xiaowu"] = "绡舞：从上家或下家开始选择座次连续的其他角色，每名角色依次选择令你摸牌或自己摸牌",
  ["#tj337__xiaowu_draw"] = "绡舞：点“确定”%src 摸一张牌，或点“取消”自己摸一张牌",
  ["@tj337__xiaowu_sand"] = "沙",

}

xiaowu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj337__xiaowu",
  card_num = 0,
  min_target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(xiaowu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if to_select == player or to_select:isRemoved() then return end
    if #selected == 0 then
      return to_select == player:getNextAlive() or to_select:getNextAlive() == player
    else
      return table.contains(selected, to_select:getNextAlive()) or table.contains(selected, to_select:getLastAlive())
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local x, to_damage = 0, {}
    for _, p in ipairs(effect.tos) do
      if not p.dead then
        if player.dead then
          p:drawCards(1, xiaowu.name)
        else
          if room:askToSkillInvoke(p, {
            skill_name = xiaowu.name,
            prompt = "#tj337__xiaowu_draw:"..player.id,
          }) then
            player:drawCards(1, xiaowu.name)
            x = x + 1
          else
            p:drawCards(1, xiaowu.name)
            table.insert(to_damage, p)
          end
        end
      end
    end
    if not player.dead then
      if x > 0 then
        room:addPlayerMark(player, "@tj337__xiaowu_sand", (x + 1) // 2)
      end
      if x < #to_damage then
        room:sortByAction(to_damage)
        for _, p in ipairs(to_damage) do
          if not p.dead then
            room:damage{
              from = player,
              to = p,
              damage = 1,
              skillName = xiaowu.name,
            }
          end
        end
      end
    end
  end,
})

-- AI: 从上家或下家起取连续一段角色；友方让我摸牌，敌方多于友方时多半自己摸牌并受伤
xiaowu:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 6,
  think = function(self, ai)
    local player = ai.player
    local best, best_val = nil, 0
    for _, dir in ipairs({ "next", "last" }) do
      local run, cur = {}, player
      while #run < 7 do
        cur = dir == "next" and cur:getNextAlive() or cur:getLastAlive()
        if cur == player or cur:isRemoved() then break end
        table.insert(run, cur)
        local f, e = 0, 0
        for _, p in ipairs(run) do
          if ai:isFriend(p) then f = f + 1 else e = e + 1 end
        end
        local v = f * 50 - e * 30 + (e > f and e * 150 or 0)
        if v > best_val then best, best_val = table.simpleClone(run), v end
      end
    end
    if best then return { {}, best }, best_val end
  end,
})
-- 被选中的角色：友方令其摸牌；敌方体力少时也让其摸（免得挨伤害），否则自己摸
xiaowu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local src = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[2]))
    if src and ai:isFriend(src) then return true end
    return ai.player.hp <= 2
  end,
})

return xiaowu
