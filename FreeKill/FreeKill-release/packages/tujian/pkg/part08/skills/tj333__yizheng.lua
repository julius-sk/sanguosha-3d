-- General: 杨彪 (tj333__yangbiao) / Skill: 义争 (tj333__yizheng)
-- adapted from jsrg/pkg/beginning/skills/yizheng.lua (FreeKill community package, GPL-3.0)
local yizheng = fk.CreateSkill {
  name = "tj333__yizheng",
}

Fk:loadTranslationTable{
  ["tj333__yizheng"] = "义争",
  [":tj333__yizheng"] = "出牌阶段限一次，你可与一名体力值不大于你的角色拼点，若你：赢，跳过其下个摸牌阶段；没赢，你减1点体力上限。",

  ["#tj333__yizheng"] = "义争：与一名体力值不大于你的角色拼点，若赢，其跳过下个摸牌阶段；没赢，你减1点体力上限",
  ["@@tj333__yizheng"] = "义争",
  ["#tj333__yizheng-damage"] = "义争：你可以对 %src 造成至多2点伤害",

}

yizheng:addEffect("active", {
  anim_type = "control",
  prompt = "#tj333__yizheng",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(yizheng.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and to_select.hp <= player.hp and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local pindian = player:pindian({target}, yizheng.name)
    if pindian.results[target].winner == player then
      if not target.dead then room:setPlayerMark(target, "@@tj333__yizheng", 1) end
    else
      if not player.dead then
        room:changeMaxHp(player, -1) -- 图鉴版：没赢，你减1点体力上限
      end
    end
  end,
})

yizheng:addEffect(fk.EventPhaseChanging, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj333__yizheng") > 0 and data.phase == Player.Draw and
      not data.skipped
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj333__yizheng", 0)
    data.skipped = true
  end,
})

local function maxNumberCard(ids)
  local best
  for _, id in ipairs(ids) do
    if not best or Fk:getCardById(id).number > Fk:getCardById(best).number then best = id end
  end
  return best
end

-- 没赢要减体力上限，所以只在有 Q/K（体力上限仅 2 时只用 K）时对敌人发动，挑手牌最少的敌人。
-- 拼点出牌（双方都会问到这里）：出点数最大的手牌。
yizheng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if (ai.data[2] or ""):startsWith("#askForPindian") then
        local id = maxNumberCard(ai:getEnabledCards())
        if id then return { { id }, {} }, 1 end
      end
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local id = maxNumberCard(player:getCardIds("h"))
    local need = player.maxHp > 2 and 12 or 13
    if player.maxHp <= 1 or not id or Fk:getCardById(id).number < need then return nil end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return nil end
    return { {}, { best } }, 150
  end,
})

return yizheng
