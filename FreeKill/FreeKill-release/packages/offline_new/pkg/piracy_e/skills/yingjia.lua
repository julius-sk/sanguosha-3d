
local yingjia = fk.CreateSkill{
  name = "ofl_shi__yingjia",
}

Fk:loadTranslationTable{
  ["ofl_shi__yingjia"] = "迎驾",
  [":ofl_shi__yingjia"] = "每局游戏限一次，一名角色的回合结束时，若你于此回合内使用了至少两张同名锦囊牌，"..
  "你可以弃置一张牌，令一名角色摸两张牌并执行一个额外回合。“迎驾”角色杀死一名其他角色后，你重置武将牌上的技能。",

  ["#ofl_shi__yingjia-choose"] = "迎驾：弃置一张手牌，令一名角色摸两张牌并获得一个额外回合",
  ["@@ofl_shi__yingjia"] = "迎驾",

  ["$ofl_shi__yingjia1"] = "行非常之事，乃有非常之功，愿将军三思。",
  ["$ofl_shi__yingjia2"] = "将军今留匡弼，事势不便，惟移驾幸许耳。",
}

yingjia:addEffect(fk.TurnEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(yingjia.name) and player:usedSkillTimes(yingjia.name, Player.HistoryGame) == 0 and
      not player:isNude() then
      local names = {}
      return #player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function(e)
        local use = e.data
        if use.from == player and use.card.type == Card.TypeTrick then
          local name = use.card.trueName
          if table.contains(names, name) then
            return true
          else
            table.insert(names, name)
          end
        end
      end, Player.HistoryTurn) == 1
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getAlivePlayers(false),
      pattern = ".",
      skill_name = yingjia.name,
      prompt = "#ofl_shi__yingjia-choose",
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
    room:addTableMarkIfNeed(to, "@@ofl_shi__yingjia", player)
    room:throwCard(event:getCostData(self).cards, yingjia.name, player, player)
    to:drawCards(2, yingjia.name)
    if not to.dead then
      to:gainAnExtraTurn(true, yingjia.name)
    end
  end,
})

yingjia:addEffect(fk.Deathed, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(yingjia.name) and
      data.killer and table.contains(data.killer:getTableMark("@@ofl_shi__yingjia"), player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skills = Fk.generals[player.general]:getSkillNameList(true)
    if player.deputyGeneral ~= "" then
      table.insertTableIfNeed(skills, Fk.generals[player.deputyGeneral]:getSkillNameList(true))
    end
    for _, s in ipairs(skills) do
      if player:hasSkill(s, true) then
        player:clearSkillHistory(s)
      end
    end
  end,
})

yingjia:addLoseEffect(function (self, player, is_death)
  local room = player.room
  for _, p in ipairs(room.players) do
    room:removeTableMark(p, "@@ofl_shi__yingjia", player)
  end
end)

return yingjia
