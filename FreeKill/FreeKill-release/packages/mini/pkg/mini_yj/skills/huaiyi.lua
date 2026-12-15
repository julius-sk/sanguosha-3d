
local huaiyi = fk.CreateSkill {
  name = "mini__huaiyi",
}

Fk:loadTranslationTable{
  ["mini__huaiyi"] = "怀异",
  [":mini__huaiyi"] = "出牌阶段限一次，你可以选择一种颜色，展示所有手牌并弃置选择颜色的牌，然后你可以获得至多X名其他角色的各一张牌"..
  "（X为你以此法弃置的手牌数）。",

  ["#mini__huaiyi"] = "怀异：选择一种颜色，弃置此颜色的手牌，获得等量名其他角色各一张牌",
  ["#mini__huaiyi-choose"] = "怀异：你可以获得至多%arg名角色各一张牌",

  ["$mini__huaiyi1"] = "此等小利，焉能安吾雄心？",
  ["$mini__huaiyi2"] = "一生纵横，怎可对他人称臣！",
}

huaiyi:addEffect("active", {
  anim_type = "control",
  prompt = "#mini__huaiyi",
  card_num = 0,
  target_num = 0,
  interaction = function (self, player)
    local choices = {}
    for _, id in ipairs(player:getCardIds("h")) do
      if not player:prohibitDiscard(id) then
        table.insertIfNeed(choices, Fk:getCardById(id):getColorString())
      end
    end
    table.removeOne(choices, "nocolor")
    return UI.ComboBox { choices = choices, all_choices = { "red", "black" } }
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(huaiyi.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local cards = table.filter(player:getCardIds("h"), function (id)
      return Fk:getCardById(id):getColorString() == self.interaction.data
    end)
    player:showCards(player:getCardIds("h"))
    cards = table.filter(cards, function (id)
      return table.contains(player:getCardIds("h"), id) and not player:prohibitDiscard(id)
    end)
    if #cards == 0 then return end
    room:throwCard(cards, huaiyi.name, player, player)
    if player.dead then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    if #targets == 0 then return end
    targets = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = #cards,
      skill_name = huaiyi.name,
      prompt = "#huaiyi-choose:::"..#cards,
    })
    if #targets > 0 then
      room:sortByAction(targets)
      for _, to in ipairs(targets) do
        if not to:isNude() and not to.dead then
          local id = room:askToChooseCard(player, {
            target = to,
            flag = "he",
            skill_name = huaiyi.name,
          })
          room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonPrey, huaiyi.name, nil, false, player)
        end
      end
    end
  end,
})

return huaiyi
