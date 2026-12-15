local taoluan = fk.CreateSkill {
  name = "ofl2__taoluan"
}

Fk:loadTranslationTable{
  ["ofl2__taoluan"] = "滔乱",
  [":ofl2__taoluan"] = "你可以将一张牌当任意基本牌或普通锦囊牌使用（每种牌名限一次，且没有角色处于濒死状态），然后你获得一名其他角色的一张牌，"..
  "若本回合第二次未获得与你以此法使用的牌类别不同的牌，此技能本回合失效且你失去1点体力。",

  ["#ofl2__taoluan"] = "滔乱：你可以将一张牌当任意基本牌或普通锦囊牌使用",
  ["@$ofl2__taoluan"] = "滔乱",
  ["#ofl2__taoluan-choose"] = "滔乱：获得一名其他角色的一张牌",

  ["$ofl2__taoluan1"] = "国家承平，神器稳固，陛下勿忧。",
  ["$ofl2__taoluan2"] = "睁开你的眼睛看看，现在是谁说了算？",
}

taoluan:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@$ofl2__taoluan", 0)
end)

taoluan:addEffect("viewas", {
  pattern = ".",
  prompt = "#ofl2__taoluan",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    local names = player:getViewAsCardNames(taoluan.name, all_names, nil, player:getTableMark("@$ofl2__taoluan"))
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk.all_card_types[self.interaction.data] ~= nil
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 or Fk.all_card_types[self.interaction.data] == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = taoluan.name
    return card
  end,
  before_use = function(self, player, use)
    player.room:addTableMark(player, "@$ofl2__taoluan", use.card.trueName)
  end,
  after_use = function(self, player, use)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    if player.dead then return end
    if #targets == 0 then
      room:addPlayerMark(player, "ofl2__taoluan-turn", 1)
      if player:getMark("ofl2__taoluan-turn") > 1 then
        room:invalidateSkill(player, taoluan.name, "-turn")
        room:loseHp(player, 1, taoluan.name, player)
      end
      return
    end
    local to = room:askToChoosePlayers(player, {
      skill_name = taoluan.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#ofl2__taoluan-choose",
      cancelable = false,
    })[1]
    local card = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = taoluan.name
    })
    local yes = Fk:getCardById(card).type ~= use.card.type
    room:obtainCard(player, card, false, fk.ReasonPrey, player, taoluan.name)
    if not player.dead and not yes then
      room:addPlayerMark(player, "ofl2__taoluan-turn", 1)
      if player:getMark("ofl2__taoluan-turn") > 1 then
        room:invalidateSkill(player, taoluan.name, "-turn")
        room:loseHp(player, 1, taoluan.name, player)
      end
    end
  end,
  enabled_at_play = function(self, player)
    return table.every(Fk:currentRoom().alive_players, function(p)
      return not p.dying
    end)
  end,
  enabled_at_response = function(self, player, response)
    return not response and
       table.every(Fk:currentRoom().alive_players, function(p)
        return not p.dying
      end) and
      #player:getViewAsCardNames(taoluan.name, Fk:getAllCardNames("bt"), nil, player:getTableMark("@$ofl2__taoluan")) > 0
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getHandlyIds() > 0 and not table.contains(player:getTableMark("@$ofl2__taoluan"), "nullification")
  end,
})

return taoluan
