-- General: 戏志才 (tj042__xizhicai) / Skill: 筹策 (tj042__chouce)
-- adapted from ol/pkg/xinghe/skills/chouce.lua (FreeKill community package, GPL-3.0)
local tj042__chouce = fk.CreateSkill{
  name = "tj042__chouce",
}

Fk:loadTranslationTable{
  ["tj042__chouce"] = "筹策",
  [":tj042__chouce"] = "当你受到1点伤害后，你可以进行判定，若结果为：红色，你令一名角色摸一张牌，若其为“先辅”角色，改为摸两张牌；黑色，你获得一名角色区域里的一张牌。",

  ["#tj042__chouce-draw"] = "筹策：令一名角色摸一张牌（若为“先辅”角色则摸两张）",
  ["#tj042__chouce-prey"] = "筹策：获得一名角色区域里的一张牌",

}

tj042__chouce:addEffect(fk.Damaged, {
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj042__chouce.name)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = tj042__chouce.name,
      pattern = {
        [".|.|black,red"] = "good",
        [".|.|red"] = "red",
        [".|.|black"] = "black",
        ["else"] = "bad",
      },
    }
    room:judge(judge)
    if not judge.results or player.dead then return false end
    if table.contains(judge.results, "red") then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room.alive_players,
        skill_name = tj042__chouce.name,
        prompt = "#tj042__chouce-draw",
        cancelable = false,
      })[1]
      local num = 1
      if player:getMark("tj042__xianfu") == to then
        num = 2
        room:setPlayerMark(player, "@[chara]tj042__xianfu", to.id)
      end
      to:drawCards(num, tj042__chouce.name)
    elseif table.contains(judge.results, "black") then
      local targets = table.filter(room.alive_players, function(p)
        if p == player then
          return #player:getCardIds("ej") > 0
        end
        return not p:isAllNude()
      end)
      if #targets == 0 then return end
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = tj042__chouce.name,
        prompt = "#tj042__chouce-prey",
        cancelable = false,
      })[1]
      local card = room:askToChooseCard(player, {
        target = to,
        flag = to == player and "ej" or "hej",
        skill_name = tj042__chouce.name,
      })
      room:obtainCard(player, card, false, fk.ReasonPrey, player, tj042__chouce.name)
    end
  end,
})

tj042__chouce:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})
-- 红：令“先辅”友方（摸两张）或自己摸牌；黑：拿自己判定区的坏牌，或拿牌最多的敌人一张
tj042__chouce:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    local player = ai.player
    local targets = ai:getEnabledTargets()
    if (ai.data[2] or ""):find("draw") then
      local xf = player:getMark("tj042__xianfu")
      if xf ~= 0 and table.contains(targets, xf) and ai:isFriend(xf) then return { xf }, 1 end
      return { player }, 1
    end
    if table.contains(targets, player) and #player:getCardIds("j") > 0 then return { player }, 1 end
    local best
    for _, p in ipairs(targets) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    return { best or targets[1] }, 1
  end,
})

return tj042__chouce
