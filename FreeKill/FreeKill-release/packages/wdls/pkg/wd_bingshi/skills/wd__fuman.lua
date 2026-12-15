local wd__fuman = fk.CreateSkill {
  name = "wd__fuman"
}

Fk:loadTranslationTable{
  ['wd__fuman'] = '抚蛮',
  ['#wd__fuman-invoke'] = '抚蛮：你可以将【杀】交给其他角色',
  ['wd__fuman&'] = '抚蛮',
  [':wd__fuman'] = '出牌阶段限一次，你可以将【杀】交给其他角色。其他角色的出牌阶段限一次，其可以将一张【杀】交给你，摸一张牌。',
}

wd__fuman:addEffect('active', {
  name = "wd__fuman",
  anim_type = "support",
  min_card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(wd__fuman.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = function(self, player, to_select, selected)
    return Fk:getCardById(to_select).trueName == "slash"
  end,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player.id
  end,
  on_use = function(self, room, effect)
    local player = room:getPlayerById(effect.from)
    local target = room:getPlayerById(effect.tos[1])
    local dummy = Fk:cloneCard("dilu")
    dummy:addSubcards(effect.cards)
    room:obtainCard(target, dummy, false, fk.ReasonGive)
    if not player:isKongcheng() then
      room:askToUseActiveSkill(player, {
        skill_name = wd__fuman.name,
        prompt = "#wd__fuman-invoke",
        cancelable = true,
      })
    end
  end,
})

wd__fuman:addEffect(fk.GameStart + fk.EventAcquireSkill + fk.EventLoseSkill + fk.Deathed, {
  can_refresh = function(self, event, target, player, data)
    if event == fk.GameStart then
      return player:hasSkill(wd__fuman.name, true)
    elseif event == fk.EventAcquireSkill or event == fk.EventLoseSkill then
      return data == wd__fuman.name
    else
      return target == player and player:hasSkill(wd__fuman.name, true, true)
    end
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if event == fk.GameStart or event == fk.EventAcquireSkill then
      if player:hasSkill(wd__fuman.name, true) then
        for _, p in ipairs(room:getOtherPlayers(player)) do
          room:handleAddLoseSkills(p, "wd__fuman&", nil, false, true)
        end
      end
    elseif event == fk.EventLoseSkill or event == fk.Deathed then
      for _, p in ipairs(room:getOtherPlayers(player, true, true)) do
        room:handleAddLoseSkills(p, "-wd__fuman&", nil, false, true)
      end
    end
  end,
})

return wd__fuman
