local gaojie = fk.CreateSkill{
  name = "mini__gaojie",
}

Fk:loadTranslationTable{
  ["mini__gaojie"] = "高节",
  [":mini__gaojie"] = "出牌阶段开始时，你可以重铸你的区域内点数最大和最小的各一张牌。" ..
  "若如此做，你可以令一名角色摸两张牌或回复1点体力，然后本回合你不能对体力值小于你的角色使用此点数区间内的牌。",

  ["#mini__gaojie-invoke"] = "高节：重铸区域内点数最大和最小的两张牌，然后可以令一名角色摸两张牌或回复1点体力",
  ["#mini__gaojie-choose"] = "高节：令一名角色摸两张牌或回复1点体力，本回合不能对体力小于你的角色使用点数区间内的牌",
  ["#mini__gaojie-choice"] = "高节：令 %dest 摸两张牌或回复1点体力",
  ["@mini__gaojie_prohibit-turn"] = "高节禁用",

  ["$mini__gaojie1"] = "幸吾早识此祸，不致家国有危。",
  ["$mini__gaojie2"] = "入则致孝于亲，出则致节于国。",
}

gaojie:addAuxActiveSkill("#mini__gaojie_active", {
  card_num = 2,
  target_num = 0,
  expand_pile = function (self, player)
    return player:getCardIds("j")
  end,
  card_filter = function (self, player, to_select, selected, selected_targets)
    if #selected < 2 then
      local min, max = 100, -1
      for _, id in ipairs(player:getCardIds("hej")) do
        local num = Fk:getCardById(id).number
        if num <= min then
          min = num
        end
        if num >= max then
          max = num
        end
      end
      if min == max then
        return Fk:getCardById(to_select).number == min
      elseif table.contains({ min, max }, Fk:getCardById(to_select).number) then
        if #selected == 0 then
          return true
        else
          if Fk:getCardById(selected[1]).number == min then
            return Fk:getCardById(to_select).number == max
          else
            return Fk:getCardById(to_select).number == min
          end
        end
      end
    end
  end,
})

gaojie:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(self.name) and
      player.phase == Player.Play and not player:isAllNude()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#mini__gaojie_active",
      prompt = "#mini__gaojie-invoke",
    })
    if success and dat then
      event:setCostData(self, { cards = dat.cards })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    local min, max = Fk:getCardById(cards[1]).number, Fk:getCardById(cards[2]).number
    if min > max then
      min, max = max, min
    end
    room:recastCard(cards, player, gaojie.name)
    if player.dead then return end
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#mini__gaojie-choose",
      skill_name = gaojie.name,
      cancelable = true,
    })
    if #to > 0 then
      to = to[1]
      local choices = { "draw2" }
      if to:isWounded() then
        table.insert(choices, "recover")
      end
      local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = gaojie.name,
        prompt = "#mini__gaojie-choice::"..to.id,
      })
      if choice == "draw2" then
        to:drawCards(2, gaojie.name)
      else
        room:recover{
          who = to,
          num = 1,
          recoverBy = player,
          skillName = gaojie.name,
        }
      end
      if player.dead then return end
      room:setPlayerMark(player, "@mini__gaojie_prohibit-turn", { min, "~", max })
    end
  end
})

gaojie:addEffect("prohibit", {
  is_prohibited = function (self, player, to, card)
    return player:getMark("@mini__gaojie_prohibit-turn") ~= 0 and to and card and
      to.hp < player.hp and
      card.number >= player:getMark("@mini__gaojie_prohibit-turn")[1] and
      card.number <= player:getMark("@mini__gaojie_prohibit-turn")[3]
  end
})

return gaojie
