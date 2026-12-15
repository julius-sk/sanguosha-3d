local shanjia = fk.CreateSkill {
  name = "mini__shanjia",
}

Fk:loadTranslationTable{
  ["mini__shanjia"] = "缮甲",
  [":mini__shanjia"] = "出牌阶段开始时，你可以摸三张牌，然后弃置三张牌（你每失去过一张装备区里的牌便少弃置一张），"..
  "然后你可以视为使用一张无距离次数限制的【杀】，若你本次没有弃置非装备牌，此【杀】伤害+1。",

  ["@mini__shanjia"] = "缮甲",
  ["#mini__shanjia-discard"] = "缮甲：你须弃置%arg张牌，若均为装备牌则视为使用的【杀】伤害+1",
  ["#mini__shanjia-slash"] = "缮甲：你可以视为使用一张无距离次数限制【杀】",

  ["$mini__shanjia1"] = "士贵其勇，兵贵其厉，我虎豹骑，二者兼具！",
  ["$mini__shanjia2"] = "虎豹雄兵，自无敌于天下！",
}

shanjia:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shanjia.name) and player.phase == Player.Play
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3, shanjia.name)
    if player.dead then return end
    local x = player:getMark("@mini__shanjia")
    local shanjia_failure = false
    if x > 0 then
      local cards = room:askToDiscard(player, {
        min_num = x,
        max_num = x,
        include_equip = true,
        skill_name = shanjia.name,
        cancelable = false,
        prompt = "#mini__shanjia-discard:::"..x,
        skip = true,
      })
      if #cards > 0 then
        shanjia_failure = table.find(cards, function (id)
          return Fk:getCardById(id).type ~= Card.TypeEquip
        end) ~= nil
        room:throwCard(cards, shanjia.name, player, player)
        if player.dead then return end
      end
    end
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = shanjia.name,
      prompt = "#mini__shanjia-slash",
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
      },
      skip = true,
    })
    if use then
      if not shanjia_failure then
        use.additionalDamage = (use.additionalDamage or 0) + 1
      end
      room:useCard(use)
    end
  end,
})
shanjia:addEffect(fk.AfterCardsMove, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(shanjia.name, true) and player:getMark("@mini__shanjia") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    if event == fk.AfterCardsMove then
      local i = 0
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip then
              i = i + 1
            end
          end
        end
      end
      if i > 0 then
        room:removePlayerMark(player, "@mini__shanjia", i)
      end
    end
  end,
})

shanjia:addAcquireEffect(function (self, player)
  player.room:setPlayerMark(player, "@mini__shanjia", 3)
end)

shanjia:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@mini__shanjia", 0)
end)

return shanjia
