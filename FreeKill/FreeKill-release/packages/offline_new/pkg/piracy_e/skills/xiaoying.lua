local xiaoying = fk.CreateSkill {
  name = "mrss__xiaoying",
}

Fk:loadTranslationTable{
  ["mrss__xiaoying"] = "枭影",
  [":mrss__xiaoying"] = "每回合限一次，当你失去装备区里的牌后，你可以令一名角色摸两张牌并回复1点体力。",

  ["#mrss__xiaoying-choose"] = "枭影：你可以令一名角色摸两张牌并回复1点体力",
}

xiaoying:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xiaoying.name) and player:usedSkillTimes(xiaoying.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = xiaoying.name,
      prompt = "#mrss__xiaoying-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    to:drawCards(2, xiaoying.name)
    if not to.dead then
      room:recover{
        who = to,
        num = 1,
        recoverBy = player,
        skillName = xiaoying.name,
      }
    end
  end,
})

return xiaoying
