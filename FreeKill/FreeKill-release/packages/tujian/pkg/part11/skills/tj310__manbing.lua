-- General: 军兀突骨 (tj310__junwutugu) / Skill: 蛮兵 (tj310__manbing)  -- original
local S = require "packages.tujian.pkg.summon_util"

local manbing = fk.CreateSkill {
  name = "tj310__manbing",
}

Fk:loadTranslationTable{
  ["tj310__manbing"] = "蛮兵",
  [":tj310__manbing"] = "召唤技，游戏开始时，你可以在场上你指定的位置召唤1个“藤甲兵”单位，体力2，计入座次和距离计算，无回合且立刻弃置获得的牌，死亡后则不计入座次和距离计算，性别男，势力与你相同，你死亡时其皆死亡。“藤甲兵”单位拥有技能“蛮勇”。",
  ["#tj310__manbing-summon"] = "蛮兵：你可以召唤“藤甲兵”（选择一名角色，单位出现在其下家）",
}

S.summoners[manbing.name] = function(player)
  local pos = S.askPosition(player, manbing.name, "#tj310__manbing-summon", true)
  if not pos then return nil end
  local unit = S.summon(player, "tj310__tengjiabing", { after = pos, hp = 2, maxHp = 2 })
  if not unit then S.fullLog(player) end
  return unit
end

manbing:addEffect(fk.GameStart, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(manbing.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.resummon(player, manbing.name)
  end,
})

-- AI：藤甲兵只怕火焰伤害，且令上家、下家受【南蛮入侵】伤害+1。召唤到敌人的下家，优先选下家也是敌人的敌人
-- （藤甲兵夹在两名敌人之间）；没有敌人时放在自己下家。
manbing:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_n = nil, -1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local n = ai:isEnemy(p:getNextAlive()) and 1 or 0
        if n > best_n then best, best_n = p, n end
      end
    end
    best = best or (table.contains(ai:getEnabledTargets(), ai.player) and ai.player)
    if best then return { best }, 1 end
    return {}, 0
  end,
})

return manbing
