-- General: 袁姬 (tj378__yuanji) / Skill: 芳妒 (tj378__fangdu)
-- original（图鉴牌面与十周年「芳妒」不同；多人拼点用引擎的 ServerPlayer:pindian）
-- 取舍：「其余角色」指参与这次拼点的其他角色，按行动顺序各视为对点数最小者使用一张【杀】
-- （无距离限制、不计入次数）；点数取拼点结算后的点数（受改点数技能影响）。
local fangdu = fk.CreateSkill {
  name = "tj378__fangdu",
}

Fk:loadTranslationTable{
  ["tj378__fangdu"] = "芳妒",
  [":tj378__fangdu"] = "出牌阶段限一次，你可以与至多两名其他角色拼点。拼点牌点数唯一最小的角色视为被其余角色各使用一张【杀】，点数唯一最大的角色摸等同于其体力值的牌，若你两者均不符，此技能视为未发动过。",

  ["#tj378__fangdu"] = "芳妒：与至多两名其他角色拼点，点数唯一最小者被其余人各【杀】一次，唯一最大者摸体力值张牌",
}

fangdu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj378__fangdu",
  card_num = 0,
  min_target_num = 1,
  max_target_num = 2,
  can_use = function(self, player)
    return player:getMark("tj378__fangdu-phase") == 0 and not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected < 2 and to_select ~= player and player:canPindian(to_select)
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local tos = table.simpleClone(effect.tos)
    room:sortByAction(tos)
    local pindian = player:pindian(tos, fangdu.name)
    -- 参与者与点数
    local list = {}
    if pindian.fromCard then table.insert(list, { player, pindian.fromCard.number }) end
    for _, to in ipairs(tos) do
      local res = pindian.results[to]
      if res and res.toCard then table.insert(list, { to, res.toCard.number }) end
    end
    if #list < 2 then room:setPlayerMark(player, "tj378__fangdu-phase", 1) return end
    local min, max = 99, -1
    for _, v in ipairs(list) do
      min = math.min(min, v[2])
      max = math.max(max, v[2])
    end
    local mins = table.filter(list, function(v) return v[2] == min end)
    local maxs = table.filter(list, function(v) return v[2] == max end)
    local loser = #mins == 1 and mins[1][1] or nil
    local winner = #maxs == 1 and maxs[1][1] or nil
    if loser then
      local others = table.map(table.filter(list, function(v) return v[1] ~= loser end), function(v) return v[1] end)
      room:sortByAction(others)
      for _, p in ipairs(others) do
        if loser.dead then break end
        if not p.dead then
          room:useVirtualCard("slash", nil, p, { loser }, fangdu.name, true)
        end
      end
    end
    if winner and not winner.dead and winner.hp > 0 then
      winner:drawCards(winner.hp, fangdu.name)
    end
    -- 若你两者均不符，此技能视为未发动过
    if (loser == player or winner == player) and not player.dead then
      room:setPlayerMark(player, "tj378__fangdu-phase", 1)
    end
  end,
})

-- AI（出牌阶段）：手里有点数 ≥ 11 的牌且还有别的手牌时，与至多两名手牌最少的敌人拼点
-- （我点数最大时摸体力值张牌，点数最小的敌人被其余人各【杀】一次）。
fangdu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    if player:getHandcardNum() < 2 or not table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).number >= 11
    end) then return nil end
    local enemies = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    if #enemies == 0 then return nil end
    table.sort(enemies, function(a, b) return a:getHandcardNum() < b:getHandcardNum() end)
    return { {}, table.slice(enemies, 1, 3) }, 60
  end,
})

return fangdu
