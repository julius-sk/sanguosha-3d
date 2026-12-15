-- General: 谋张松 (tj133__mouzhangsong)
-- Skill: 献图 (tj133__xiantu)
-- adapted from yj/pkg/yj2014/skills/xiantu.lua

local xiantu = fk.CreateSkill {
  name = "tj133__xiantu",
}

Fk:loadTranslationTable{
  ["tj133__xiantu"] = "献图",
  [":tj133__xiantu"] = "其他角色的出牌阶段开始时，你可以摸两张牌，然后将两张牌交给其。此阶段结束时，若其于此阶段未造成过伤害，你失去1点体力。",

  ["#tj133__xiantu-invoke"] = "献图：你可以摸两张牌并交给 %dest 两张牌",
  ["#tj133__xiantu-give"] = "献图：选择交给 %dest 的两张牌",
}

xiantu:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(xiantu.name) and target.phase == Player.Play and
      not target.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = xiantu.name,
      prompt = "#tj133__xiantu-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj133__xiantu-phase", 1)
    player:drawCards(2, xiantu.name)
    if player.dead or player:isNude() or target.dead then return end
    local cards = room:askToCards(player, {
      skill_name = xiantu.name,
      include_equip = true,
      min_num = 2,
      max_num = 2,
      prompt = "#tj133__xiantu-give::"..target.id,
      cancelable = false,
    })
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, target, fk.ReasonGive, xiantu.name, nil, false, player)
    end
  end,
})

xiantu:addEffect(fk.EventPhaseEnd, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Play and player:getMark("tj133__xiantu-phase") > 0 and not player.dead and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == target
      end, Player.HistoryPhase) == 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:loseHp(player, 1, xiantu.name)
  end,
})

-- 只帮友方，且自己体力≥2（对方没造成伤害要失去1点体力）
xiantu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isFriend(to) and ai.player.hp >= 2
  end,
})
-- 交牌：优先给伤害牌（帮其造成伤害免掉掉血），其余给最不值钱的
xiantu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local pick = table.filter(cards, function(id) return Fk:getCardById(id).is_damage_card end)
    for _, id in ipairs(cards) do
      if #pick >= data.min_num then break end
      table.insertIfNeed(pick, id)
    end
    return table.slice(pick, 1, data.min_num + 1), 1
  end,
})

return xiantu
