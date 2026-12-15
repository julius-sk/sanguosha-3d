-- General: 荀谌 (tj324__xunchen) / Skill: 锋略 (tj324__fenglve)
-- 图鉴版；拼点结果的处理参考 tenyear/pkg/tenyear_huicui/skills/fenglue.lua (FreeKill community package, GPL-3.0)
local fenglve = fk.CreateSkill {
  name = "tj324__fenglve",
}

Fk:loadTranslationTable{
  ["tj324__fenglve"] = "锋略",
  [":tj324__fenglve"] = "出牌阶段限一次，你可以与一名角色拼点，若你赢，该你视为对该角色使用一张【兵临城下】；若其赢，其获得你拼点的牌；若你与其均没赢，视为你此阶段未发动“锋略”。",

  ["#tj324__fenglve"] = "锋略：与一名角色拼点，若你赢，视为对其使用【兵临城下】",
}

fenglve:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj324__fenglve",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:getMark("tj324__fenglve-phase") == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(player, "tj324__fenglve-phase", 1)
    local pindian = player:pindian({ target }, fenglve.name)
    local result = pindian.results[target]
    if not result then return end
    if result.winner == player then
      if player.dead or target.dead then return end
      -- 【兵临城下】用手杀版（用户裁定，见 docs/rules-glossary.md）
      local name = Fk.all_card_types["mobile__enemy_at_the_gates"] and "mobile__enemy_at_the_gates" or "enemy_at_the_gates"
      if Fk.all_card_types[name] then
        local card = Fk:cloneCard(name)
        card.skillName = fenglve.name
        if not player:isProhibited(target, card) then
          room:useVirtualCard(name, nil, player, target, fenglve.name, true)
        end
      end
    elseif result.winner == target then
      if not target.dead and pindian.fromCard and room:getCardArea(pindian.fromCard) == Card.DiscardPile then
        room:obtainCard(target, pindian.fromCard, true, fk.ReasonJustMove, target, fenglve.name)
      end
    else
      room:setPlayerMark(player, "tj324__fenglve-phase", 0)
    end
  end,
})

local function maxNumberCard(ids)
  local best
  for _, id in ipairs(ids) do
    if not best or Fk:getCardById(id).number > Fk:getCardById(best).number then best = id end
  end
  return best
end

-- 出牌阶段：手里有 J 以上的牌时，拼点手牌最少的敌人（赢了对其用【兵临城下】）。
-- 拼点出牌（双方都会问到这里）：出点数最大的手牌。
fenglve:addAI(Fk.Ltk.AI.newActiveStrategy {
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
    if not id or Fk:getCardById(id).number < 11 or player:getHandcardNum() < 2 then return nil end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return nil end
    return { {}, { best } }, 150
  end,
})

return fenglve
