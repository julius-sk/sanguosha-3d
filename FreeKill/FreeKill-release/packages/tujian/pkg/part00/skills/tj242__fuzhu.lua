-- General: 徐氏 (tj242__xushi)
-- Skill: 伏诛 (tj242__fuzhu)
-- adapted from yj/pkg/yj2017/skills/fuzhu.lua (GPL-3.0)
local tj242__fuzhu = fk.CreateSkill {
  name = "tj242__fuzhu",
}

Fk:loadTranslationTable{
  ["tj242__fuzhu"] = "伏诛",
  [":tj242__fuzhu"] = "一名角色的结束阶段，若牌堆剩余牌数不大于你体力值的十倍，则你可以依次对其使用牌堆中所有的【杀】（不能超过游戏人数），然后洗牌。",

  ["#tj242__fuzhu-invoke"] = "伏诛：你可以对 %dest 使用牌堆中所有【杀】！",
}

tj242__fuzhu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj242__fuzhu.name) and target ~= player and target.phase == Player.Finish and
      not target.dead and #player.room.draw_pile <= 10 * player.hp
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tj242__fuzhu.name,
      prompt = "#tj242__fuzhu-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    repeat
      n = n + 1
      local no_slash = true
      local slash
      for i = #room.draw_pile, 1, -1 do
        slash = Fk:getCardById(room.draw_pile[i])
        if slash.trueName == "slash" and player:canUseTo(slash, target, { bypass_times = true, bypass_distances = true }) then
          no_slash = false
          room:useCard({
            from = player,
            tos = {target},
            card = slash,
            extraUse = true,
          })
          break
        end
      end
      if no_slash then break end
    until (n >= #room.players or player.dead or target.dead or #room.draw_pile > 10 * player.hp)
    room:shuffleDrawPile()
  end,
})

-- AI：只对敌人发动。
tj242__fuzhu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return tj242__fuzhu
