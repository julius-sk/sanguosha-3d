
local taoluan = fk.CreateSkill {
  name = "ofl3__taoluan",
}

Fk:loadTranslationTable{
  ["ofl3__taoluan"] = "滔乱",
  [":ofl3__taoluan"] = "你可以将一张牌当任意一张本回合未被使用过的基本牌或普通锦囊牌使用，然后你令一名其他角色"..
  "选择一项：1.交给你X张类别不同的牌；2.你失去X点体力，此技能本回合失效（X为你本回合发动此技能次数，至多为3）。",

  ["#ofl3__taoluan"] = "滔乱：将一张牌当任意基本牌或普通锦囊牌使用",
  ["@$ofl3__taoluan-turn"] = "滔乱",
  ["#ofl3__taoluan-choose"] = "滔乱：令一名其他角色交给你%arg2张非%arg，或你失去1点体力且本回合“滔乱”失效",
  ["#ofl3__taoluan-ask"] = "滔乱：你需交给 %src %arg2张非%arg，否则其失去%arg2点体力且本回合“滔乱”失效",

  ["$ofl3__taoluan1"] = "要给陛下看的文书先让我过目。",
  ["$ofl3__taoluan2"] = "哼，要想办事不知道该找谁吗？"
}

taoluan:addEffect("viewas", {
  pattern = ".",
  prompt = "#ofl3__taoluan",
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("bt")
    local names = player:getViewAsCardNames(taoluan.name, all_names, nil, player:getTableMark("@$ofl3__taoluan-turn"))
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  handly_pile = true,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or Fk.all_card_types[self.interaction.data] == nil then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addSubcard(cards[1])
    card.skillName = taoluan.name
    return card
  end,
  after_use = function(self, player, use)
    if player.dead or #player.room:getOtherPlayers(player, false) == 0 then return end
    local room = player.room
    local type = use.card:getTypeString()
    local n = math.min(player:usedSkillTimes(taoluan.name, Player.HistoryTurn), 3)
    local to = room:askToChoosePlayers(player, {
      skill_name = taoluan.name,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      prompt = "#ofl3__taoluan-choose:::"..type..":"..n,
      cancelable = false,
    })[1]
    local card = room:askToCards(to, {
      skill_name = taoluan.name,
      include_equip = true,
      min_num = n,
      max_num = n,
      pattern = ".|.|.|.|.|^"..type,
      prompt = "#ofl3__taoluan-ask:"..player.id.."::"..type..":"..n,
      cancelable = true,
    })
    if #card > 0 then
      room:obtainCard(player, card, false, fk.ReasonGive, to, taoluan.name)
    else
      room:invalidateSkill(player, taoluan.name, "-turn")
      room:loseHp(player, n, taoluan.name, player)
    end
  end,
  enabled_at_response = function(self, player, response)
    return not response and #player:getHandlyIds() > 0 and
      #player:getViewAsCardNames(taoluan.name, Fk:getAllCardNames("bt"), nil, player:getTableMark("@$ofl3__taoluan-turn")) > 0
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getHandlyIds() > 0 and not table.contains(player:getTableMark("@$ofl3__taoluan-turn"), "nullification")
  end,
})

taoluan:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function(self, event, target, player, data)
    return player:hasSkill(taoluan.name, true) and
      (data.card.type == Card.TypeTrick or data.card:isCommonTrick())
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "@$ofl3__taoluan-turn", data.card.trueName)
  end,
})

taoluan:addAcquireEffect(function (self, player, is_start)
  if not is_start then
    local room = player.room
    local mark = {}
    room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
      local use = e.data
      if use.card.type == Card.TypeTrick or use.card:isCommonTrick() then
        table.insertIfNeed(mark, use.card.trueName)
      end
    end, Player.HistoryTurn)
    if #mark > 0 then
      room:setPlayerMark(player, "@$ofl3__taoluan-turn", mark)
    end
  end
end)

taoluan:addAI(nil, "vs_skill")

return taoluan
