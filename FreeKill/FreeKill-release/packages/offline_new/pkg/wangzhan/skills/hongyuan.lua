
local hongyuan = fk.CreateSkill{
  name = "wzzz__hongyuan",
}

Fk:loadTranslationTable{
  ["wzzz__hongyuan"] = "弘援",
  [":wzzz__hongyuan"] = "摸牌阶段结束时，你可以依次交给至多两名其他角色各一张牌。",

  ["#wzzz__hongyuan-give"] = "弘援：你可以将一张牌交给一名角色",

  ["$wzzz__hongyuan1"] = "诸将莫慌，粮草已到。",
  ["$wzzz__hongyuan2"] = "自舍其身，施于天下。",
}

hongyuan:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(hongyuan.name) and player.phase == Player.Draw and
      not player:isNude()
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = room:getOtherPlayers(player, false)
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = hongyuan.name,
      prompt = "#wzzz__hongyuan-give",
      cancelable = true,
      no_indicate = true
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards ---@type integer[]
    local tos = event:getCostData(self).tos ---@type ServerPlayer[]
    room:obtainCard(tos[1], cards, false, fk.ReasonGive, player, hongyuan.name)
    if player.dead or player:isNude() then return end
    local targets = room:getOtherPlayers(player, false)
    table.removeOne(targets, tos[1])
    if #targets == 0 then return end
    tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = hongyuan.name,
      prompt = "#wzzz__hongyuan-give",
      cancelable = true,
      no_indicate = true
    })
    if #tos > 0 and #cards > 0 then
      room:obtainCard(tos[1], cards, false, fk.ReasonGive, player, hongyuan.name)
    end
  end,
})

return hongyuan
