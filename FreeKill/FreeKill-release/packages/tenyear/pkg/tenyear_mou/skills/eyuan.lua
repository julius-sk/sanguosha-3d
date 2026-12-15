
local eyuan = fk.CreateSkill {
  name = "eyuan",
  attached_skill_name = "eyuan&",
}

Fk:loadTranslationTable{
  ["eyuan"] = "恶援",
  [":eyuan"] = "每名角色出牌阶段限一次，其可以交给你任意张牌并展示之，然后你选择等量的其他角色，若其中："..
  "伤害牌/非伤害牌较多，你视为对这些角色使用一张【杀】/【南蛮入侵】。若你没有因此造成伤害，你受到1点火焰伤害并减1点体力上限。",

  ["#eyuan"] = "恶援：展示任意张牌，根据伤害牌/非伤害牌较多，视为对等量角色使用【杀】/【南蛮入侵】",
  ["#eyuan-choose"] = "恶援：视为对%arg名其他角色使用【%arg2】",

  ["$eyuan1"] = "",
  ["$eyuan2"] = "",
}

eyuan:addEffect("active", {
  anim_type = "offensive",
  prompt = "#eyuan",
  min_card_num = 1,
  player_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(eyuan.name, Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local n1, n2 = 0, 0
    for _, id in ipairs(effect.cards) do
      if Fk:getCardById(id).is_damage_card then
        n1 = n1 + 1
      else
        n2 = n2 + 1
      end
    end
    local ids = table.filter(effect.cards, function (id)
      return not table.contains(player:getCardIds("h"), id)
    end)
    if #ids > 0 then
      room:moveCardTo(ids, Card.PlayerHand, player, fk.ReasonGive, eyuan.name, nil, false, player)
      if player.dead then return end
    end
    player:showCards(effect.cards)
    if player.dead then return end
    if n1 == n2 then
      room:damage{
        to = player,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = eyuan.name,
      }
      return
    end
    local name = n1 > n2 and "slash" or "savage_assault"
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not player:isProhibited(p, Fk:cloneCard(name, nil, nil, eyuan.name))
    end)
    if player:getMark("@@fenluan") > 0 then
      room:setPlayerMark(player, "@@fenluan", 0)
    elseif #targets > 0 then
      targets = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = #effect.cards,
        max_num = #effect.cards,
        prompt = "#eyuan-choose:::"..#effect.cards..":"..name,
        skill_name = eyuan.name,
        cancelable = false,
      })
    end
    local use
    if #targets > 0 then
      room:sortByAction(targets)
      use = room:useVirtualCard(name, nil, player, targets, eyuan.name, true)
    end
    if not (use and use.damageDealt) and not player.dead then
      room:damage{
        to = player,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = eyuan.name,
      }
      if not player.dead then
        room:changeMaxHp(player, -1)
      end
    end
  end,
})

return eyuan
