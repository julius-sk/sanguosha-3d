local zhendu = fk.CreateSkill {
  name = "ofl__zhendu",
}

Fk:loadTranslationTable{
  ["ofl__zhendu"] = "鸩毒",
  [":ofl__zhendu"] = "其他角色的出牌阶段开始时，你可以摸一张牌，然后弃一张牌，若如此做，其视为使用一张【酒】，然后你对其造成1点伤害，"..
  "其本回合下一张以你为目标的牌无效。",

  ["#ofl__zhendu-invoke"] = "鸩毒：摸一张牌并弃一张牌，视为 %dest 使用【酒】并其造成1点伤害",
  ["@@ofl__zhendu-turn"] = "鸩毒",

  ["$ofl__zhendu1"] = "谁要跟我争宠，我就让她死！",
  ["$ofl__zhendu2"] = "我不能让皇儿地位不保！",
}

zhendu:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Play and player:hasSkill(zhendu.name) and target ~= player
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = zhendu.name,
      prompt = "#ofl__zhendu-invoke::"..target.id,
    }) then
      event:setCostData(self, { tos = {target} })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, zhendu.name)
    if player.dead or
    #room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = zhendu.name,
      cancelable = false,
    }) == 0 or target.dead then return end
    if target:canUseTo(Fk:cloneCard("analeptic"), target) then
      room:useVirtualCard("analeptic", nil, target, target, zhendu.name, false)
      if target.dead then return end
      room:damage{
        from = player,
        to = target,
        damage = 1,
        skillName = zhendu.name,
      }
      if not player.dead then
        room:setPlayerMark(player, "@@ofl__zhendu-turn", target)
      end
    end
  end,
})

zhendu:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return player:getMark("@@ofl__zhendu-turn") == target and
      table.contains(data.tos, player)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@ofl__zhendu-turn", 0)
    data:setNullified()
  end,
})

return zhendu
