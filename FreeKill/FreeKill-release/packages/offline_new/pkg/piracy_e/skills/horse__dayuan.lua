local dayuan = fk.CreateSkill({
  name = "horse__dayuan",
})

Fk:loadTranslationTable{
  ["horse__dayuan"] = "妲媛",
  [":horse__dayuan"] = "出牌阶段开始时，你可以选择一名其他角色并弃置一张手牌，然后你与其各摸一张牌并各回复1点体力，本轮计算距离时-1。",

  ["#horse__dayuan-choose" ] = "妲媛：弃置一张手牌并一名角色，与其各摸一张牌、回复1点体力、本轮计算距离-1",
  ["@horse__dayuan-round"] = "妲媛",
}

dayuan:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(dayuan.name) and player.phase == Player.Play and
      not player:isKongcheng() and #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".|.|.|hand",
      skill_name = dayuan.name,
      prompt = "#horse__dayuan-choose",
      cancelable = true,
      will_throw = true,
    })
    if #tos > 0 and #cards == 1 then
      event:setCostData(self, {tos = tos, cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    room:throwCard(event:getCostData(self).cards, dayuan.name, player, player)
    if not player.dead then
      player:drawCards(1, dayuan.name)
    end
    if not to.dead then
      to:drawCards(1, dayuan.name)
    end
    if not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = dayuan.name,
      }
    end
    if not to.dead then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = dayuan.name,
      }
    end
    if not player.dead then
      room:addPlayerMark(player, "@horse__dayuan-round", 1)
    end
    if not to.dead then
      room:addPlayerMark(to, "@horse__dayuan-round", 1)
    end
  end,
})

dayuan:addEffect("distance", {
  correct_func = function(self, from, to)
    return -from:getMark("@horse__dayuan-round")
  end,
})

return dayuan
