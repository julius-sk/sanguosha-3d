local zhiyit = fk.CreateSkill{
  name = "zhiyit",
}

Fk:loadTranslationTable{
  ["zhiyit"] = "知意",
  [":zhiyit"] = "每回合限一次，当你获得牌后或其他角色获得你的牌后，若你手牌中有其他此颜色的牌，你可以令一名角色摸一张牌。",

  ["#zhiyit-choose"] = "知意：你可以令一名角色摸一张牌",

  ["$zhiyit1"] = "君心自系天下，然惜君劳苦者，唯妾一人。",
  ["$zhiyit2"] = "庙堂风波起，阖归此户，自有清安。",
}

zhiyit:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhiyit.name) and
      player:usedSkillTimes(zhiyit.name, Player.HistoryTurn) == 0 and not player:isKongcheng() then
      local handcards = player:getCardIds("h")
      local colors = {}
      --待定：未实测，一般来讲得到牌以在自己手牌区的信息为准，失去牌以在原区域信息为准
      for _, move in ipairs(data) do
        if move.to and move.toArea == Card.PlayerHand then
          if move.to == player then
            for _, info in ipairs(move.moveInfo) do
              if table.removeOne(handcards, info.cardId) then
                table.insert(colors, Fk:getCardById(info.cardId).color)
              end
            end
          elseif move.from == player then
            for _, info in ipairs(move.moveInfo) do
              if table.contains({ Player.Hand, Player.Equip }, info.fromArea) then
                table.insert(colors, info.beforeCard.color)
              end
            end
          end
        end
      end
      if #colors > 0 then
        for _, id in ipairs(handcards) do
          local color = Fk:getCardById(id).color
          if color ~= Card.NoColor and table.contains(colors, color) then
            return true
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = room.alive_players,
      min_num = 1,
      max_num = 1,
      prompt = "#zhiyit-choose",
      skill_name = zhiyit.name,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    event:getCostData(self).tos[1]:drawCards(1, zhiyit.name)
  end,
})

local AI = Fk.Ltk.AI
zhiyit:addAI(AI.reuse("zuoding", AI.ChoosePlayersStrategy))

return zhiyit
