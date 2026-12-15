local jujian = fk.CreateSkill {
  name = "mini__jujian",
}

Fk:loadTranslationTable{
  ["mini__jujian"] = "举荐",
  [":mini__jujian"] = "结束阶段，你可以弃置一张非基本牌，令一名角色选择一项：摸两张牌；回复1点体力。",

  ["#mini__jujian-choose"] = "举荐：你可以弃置一张非基本牌，令一名角色摸牌/回复体力",

  ["$mini__jujian1"] = "大汉中兴，皆系此人。",
  ["$mini__jujian2"] = "大贤不可屈就，将军需当亲往。",
}

jujian:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jujian.name) and player.phase == Player.Finish and
      not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, card = room:askToChooseCardsAndPlayers(player, {
      skill_name = jujian.name,
      min_num = 1,
      max_num = 1,
      min_card_num = 1,
      max_card_num = 1,
      targets = room.alive_players,
      pattern = ".|.|.|.|.|^basic",
      prompt = "#mini__jujian-choose",
      cancelable = true,
      skip = true,
      will_throw = true,
    })
    if #tos > 0 then
      event:setCostData(self, {tos = tos, cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:throwCard(event:getCostData(self).cards, jujian.name, player, player)
    if to.dead then return end
    local choices = {"draw2"}
    if to:isWounded() then
      table.insert(choices, "recover")
    end
    local choice = room:askToChoice(to, {
      choices = choices,
      skill_name = jujian.name,
      all_choices = {"draw2", "recover"}
    })
    if choice == "draw2" then
      to:drawCards(2, jujian.name)
    elseif choice == "recover" then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = jujian.name,
      }
    end
  end,
})

return jujian