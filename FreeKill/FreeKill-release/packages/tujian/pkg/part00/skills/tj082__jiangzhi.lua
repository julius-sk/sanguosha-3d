-- General: 莫琼树 (tj082__moqiongshu)
-- Skill: 绛脂 (tj082__jiangzhi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/jiangzhi.lua (GPL-3.0)
local tj082__jiangzhi = fk.CreateSkill {
  name = "tj082__jiangzhi",
}

Fk:loadTranslationTable{
  ["tj082__jiangzhi"] = "绛脂",
  [":tj082__jiangzhi"] = "当你成为基本牌或普通锦囊牌的不唯一目标后，你可以判定，若结果为：红色，你摸三张牌；黑色，你可以弃置一名其他角色的至多两张牌。",

  ["#tj082__jiangzhi-discard"] = "绛脂：你可以弃置一名其他角色至多两张牌",
}

tj082__jiangzhi:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj082__jiangzhi.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      not data:isOnlyTarget(player)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = tj082__jiangzhi.name,
      pattern = {
        [".|.|black,red"] = "good",
        [".|.|red"] = "red",
        [".|.|black"] = "black",
        ["else"] = "bad",
      },
    }
    room:judge(judge)
    if not judge.results then return end
    if player.dead then return end
    if table.contains(judge.results, "red") then
      player:drawCards(3, tj082__jiangzhi.name)
    elseif table.contains(judge.results, "black") then
      local targets = table.filter(room.alive_players, function(p)
        return p ~= player and not p:isNude()
      end)
      if #targets == 0 then return end
      targets = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj082__jiangzhi-discard",
        skill_name = tj082__jiangzhi.name,
        cancelable = true,
      })
      if #targets > 0 then
        local to = targets[1]
        local cards = room:askToChooseCards(player, {
          target = to,
          min = 1,
          max = 2,
          flag = "he",
          skill_name = tj082__jiangzhi.name
        })
        room:throwCard(cards, tj082__jiangzhi.name, to, player)
      end
    end
  end,
})

-- AI：判定没有代价，总是发动；黑色时弃置牌最多的敌人的牌（没有敌人可选就不弃）。
tj082__jiangzhi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tj082__jiangzhi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or #p:getCardIds("he") > #best:getCardIds("he")) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return tj082__jiangzhi
