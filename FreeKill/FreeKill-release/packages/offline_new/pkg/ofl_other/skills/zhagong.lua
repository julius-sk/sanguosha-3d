local zhagong = fk.CreateSkill {
  name = "zhagong",
}

Fk:loadTranslationTable{
  ["zhagong"] = "诈觥",
  [":zhagong"] = "出牌阶段开始时，你可以令一名其他角色选择一项：1.其本回合所有手牌视为【酒】并受到你对其造成的1点伤害；"..
  "2.其视为对你使用一张【酒】并对你造成1点伤害。",

  ["#zhagong-choose"] = "诈觥：你可以令一名其他角色一项",
  ["zhagong1"] = "本回合所有手牌视为【酒】，其对你造成1点伤害",
  ["zhagong2"] = "你视为对其使用一张【酒】，你对其造成1点伤害",
  ["@@zhagong-turn"] = "诈觥",

  ["$zhagong1"] = "",
  ["$zhagong2"] = "",
}

zhagong:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(zhagong.name) and player.phase == Player.Play and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#zhagong-choose",
      skill_name = zhagong.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = room:askToChoice(to, {
      skill_name = zhagong.name,
      choices = { "zhagong1", "zhagong2" },
    })
    if choice == "zhagong1" then
      room:setPlayerMark(to, "@@zhagong-turn", 1)
      to:filterHandcards()
      room:damage{
        from = player,
        to = to,
        damage = 1,
        skillName = zhagong.name,
      }
    else
      room:useVirtualCard("analeptic", {}, to, player, zhagong.name, false)
      if not player.dead then
        room:damage{
          from = to,
          to = player,
          damage = 1,
          skillName = zhagong.name,
        }
      end
    end
  end,
})

zhagong:addEffect("filter", {
  mute = true,
  card_filter = function(self, card, player)
    return player:getMark("@@zhagong-turn") > 0 and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("analeptic", card.suit, card.number)
  end,
})

return zhagong
