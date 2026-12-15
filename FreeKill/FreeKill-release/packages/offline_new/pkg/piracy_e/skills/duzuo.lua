
local duzuo = fk.CreateSkill {
  name = "ofl__duzuo",
}

Fk:loadTranslationTable{
  ["ofl__duzuo"] = "督佐",
  [":ofl__duzuo"] = "你不因此技能获得牌后，你可以令你和另一名角色依次摸一张牌。",

  ["#ofl__duzuo-choose"] = "督佐：你可以与一名角色各摸一张牌",

  ["$ofl__duzuo1"] = "曹贼不识水战，何惧水上争锋。",
  ["$ofl__duzuo2"] = "今受主公重托，安敢不全力一战。",
}

duzuo:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(duzuo.name) and #player.room:getOtherPlayers(player, false) > 0 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Player.Hand and move.skillName ~= duzuo.name then
          return true
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#ofl__duzuo-choose",
      skill_name = duzuo.name,
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    player:drawCards(1, duzuo.name)
    if not to.dead then
      to:drawCards(1, duzuo.name)
    end
  end,
})

duzuo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy{
  choose_players = function(self, ai)
    return ai:askToChoosePlayers({
      targets = ai:getEnabledTargets(),
      min_num = 0,
      max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function (logic, p)
        logic:drawCards(ai.player, 1)
        logic:drawCards(p, 1)
      end,
    })
  end,
})

return duzuo
