-- General: 何太后 (tj290__hetaihou)
-- Skill: 弄权 (tj290__nongquan)
-- original
local nongquan = fk.CreateSkill {
  name = "tj290__nongquan",
  tags = { Skill.Limited },
  related_skills = { "tj290__dushi" },
}

Fk:loadTranslationTable{
  ["tj290__nongquan"] = "弄权",
  [":tj290__nongquan"] = "限定技，一名角色脱离濒死时，你可以摸三张牌然后与其获得“毒逝”。",

  ["#tj290__nongquan-invoke"] = "弄权：是否摸三张牌，然后你与 %dest 获得“毒逝”？",
}

nongquan:addEffect(fk.AfterDying, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(nongquan.name) and not target.dead and
      player:usedSkillTimes(nongquan.name, Player.HistoryGame) == 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = nongquan.name,
      prompt = "#tj290__nongquan-invoke::" .. target.id,
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3, nongquan.name)
    for _, p in ipairs({ player, target }) do
      if not p.dead and not p:hasSkill("tj290__dushi", true) then
        room:handleAddLoseSkills(p, "tj290__dushi")
      end
    end
  end,
})

-- AI：只在脱离濒死的是敌人时发动（摸三张；其获得“毒逝”后队友不能再用【桃】救它，自己也会获得“毒逝”）。
nongquan:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return nongquan
