local kuangbiao = fk.CreateSkill {
  name = "mini__kuangbiao",
}

Fk:loadTranslationTable{
  ["mini__kuangbiao"] = "狂飙",
  [":mini__kuangbiao"] = "每回合首次有角色受到伤害后，你可以令其摸一张牌，然后获得其区域内一张牌。",

  ["#mini__kuangbiao-invoke"] = "狂飙：你可以令 %dest 摸一张牌，然后获得其区域内一张牌",

  ["$mini__kuangbiao1"] = "事到如今，不得不行了。",
  ["$mini__kuangbiao2"] = "非常之时，当行以雷霆手段。",
}

kuangbiao:addEffect(fk.Damaged, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(kuangbiao.name) and
      player:usedSkillTimes(kuangbiao.name, Player.HistoryTurn) == 0 and not target.dead then
      local room = player.room
      local damage_events = room.logic:getActualDamageEvents(1, Util.TrueFunc, Player.HistoryTurn)
      return #damage_events == 1 and damage_events[1].data == data
    end
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = kuangbiao.name,
      prompt = "#mini__kuangbiao-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    target:drawCards(1, kuangbiao.name)
    if not player.dead and not data.to:isAllNude() then
      local card = room:askToChooseCard(player, {
        target = target,
        flag = "hej",
        skill_name = kuangbiao.name,
      })
      if not table.contains(player:getCardIds("h"), card) then
        room:obtainCard(player, card, false, fk.ReasonPrey, player, kuangbiao.name)
      end
    end
  end,
})

return kuangbiao
