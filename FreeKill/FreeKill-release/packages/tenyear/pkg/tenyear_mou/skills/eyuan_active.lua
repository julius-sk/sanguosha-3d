
local eyuan_active = fk.CreateSkill {
  name = "eyuan&",
}

Fk:loadTranslationTable{
  ["eyuan&"] = "恶援",
  [":eyuan&"] = "出牌阶段限一次，你可以交给兀突骨任意张牌并展示之，然后其选择等量的其他角色，若其中："..
  "伤害牌/非伤害牌较多，其视为对这些角色使用一张【杀】/【南蛮入侵】。若其没有因此造成伤害，其受到1点火焰伤害并减1点体力上限。",

  ["#eyuan&"] = "恶援：交给兀突骨任意张牌，根据伤害牌/非伤害牌较多，其视为对等量角色使用【杀】/【南蛮入侵】",
}

eyuan_active:addEffect("active", {
  mute = true,
  prompt = "#eyuan&",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return table.find(Fk:currentRoom().alive_players, function (p)
      return p ~= player and p:hasSkill("eyuan") and p:usedSkillTimes("eyuan", Player.HistoryPhase) == 0
    end)
  end,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0 and to_select:hasSkill("eyuan") and
      to_select:usedSkillTimes("eyuan", Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:notifySkillInvoked(target, "eyuan", "offensive")
    target:broadcastSkillInvoke("eyuan")
    target:addSkillUseHistory("eyuan", 1)
    local n1, n2 = 0, 0
    for _, id in ipairs(effect.cards) do
      if Fk:getCardById(id).is_damage_card then
        n1 = n1 + 1
      else
        n2 = n2 + 1
      end
    end
    room:moveCardTo(effect.cards, Card.PlayerHand, target, fk.ReasonGive, "eyuan", nil, false, player)
    if target.dead then return end
    target:showCards(effect.cards)
    if target.dead then return end
    if n1 == n2 then
      room:damage{
        to = target,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = "eyuan",
      }
      return
    end
    local name = n1 > n2 and "slash" or "savage_assault"
    local targets = table.filter(room:getOtherPlayers(target, false), function (p)
      return not target:isProhibited(p, Fk:cloneCard(name, nil, nil, "eyuan"))
    end)
    if target:getMark("@@fenluan") > 0 then
      room:setPlayerMark(target, "@@fenluan", 0)
    elseif #targets > 0 then
      targets = room:askToChoosePlayers(target, {
        targets = targets,
        min_num = #effect.cards,
        max_num = #effect.cards,
        prompt = "#eyuan-choose:::"..#effect.cards..":"..name,
        skill_name = "eyuan",
        cancelable = false,
      })
    end
    local use
    if #targets > 0 then
      room:sortByAction(targets)
      use = room:useVirtualCard(name, nil, target, targets, "eyuan", true)
    end
    if not (use and use.damageDealt) and not target.dead then
      room:damage{
        to = target,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = "eyuan",
      }
      if not target.dead then
        room:changeMaxHp(target, -1)
      end
    end
  end,
})

return eyuan_active
