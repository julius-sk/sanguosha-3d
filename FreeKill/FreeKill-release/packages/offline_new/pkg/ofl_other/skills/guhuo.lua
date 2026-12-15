
local guhuo = fk.CreateSkill{
  name = "ofl_ex__guhuo",
  related_skills = { "huifen" },
  max_branches_use_time = {
    ["basic"] = {
      [Player.HistoryTurn] = 1
    },
    ["trick"] = {
      [Player.HistoryTurn] = 1
    },
  }
}

Fk:loadTranslationTable {
  ["ofl_ex__guhuo"] = "蛊惑",
  [":ofl_ex__guhuo"] = "每回合每种类别限一次，你可以扣置一张手牌当任意基本牌或普通锦囊牌使用，手牌数大于你的角色依次选择是否质疑，"..
  "然后翻开此牌：若为假，此牌作废，选择不质疑的角色各交给你一张手牌；若为真，质疑的角色依次失去1点体力并获得〖恚怒〗。",

  ["#ofl_ex__guhuo"] = "蛊惑：扣置一张手牌当任意基本牌或普通锦囊牌使用，手牌数大于你的角色选择是否质疑",
  ["#ofl_ex__guhuo-give"] = "蛊惑：请交给 %src 一张手牌",
}

guhuo:addEffect("viewas", {
  pattern = ".",
  prompt = "#ofl_ex__guhuo",
  interaction = function(self, player)
    local all_names = {}
    if guhuo:withinBranchTimesLimit(player, "basic", Player.HistoryTurn) then
      table.insertTable(all_names, Fk:getAllCardNames("b"))
    end
    if guhuo:withinBranchTimesLimit(player, "trick", Player.HistoryTurn) then
      table.insertTable(all_names, Fk:getAllCardNames("t"))
    end
    local names = player:getViewAsCardNames(guhuo.name, all_names)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".|.|.|^equip",
  },
  view_as = function(self, player, cards)
    if #cards ~= 1 or not self.interaction.data then return end
    local card = Fk:cloneCard(self.interaction.data)
    card:addFakeSubcards(cards)
    card.skillName = guhuo.name
    return card
  end,
  before_use = function(self, player, use)
    local room = player.room
    player:addSkillBranchUseHistory(guhuo.name, use.card:getTypeString(), 1)
    local cards = use.card.fake_subcards
    local card_id = cards[1]
    room:moveCardTo(cards, Card.Processing, nil, fk.ReasonPut, guhuo.name, nil, false, player)
    local targets = use.tos
    if targets and #targets > 0 then
      room:sendLog{
        type = "#guhuo_use",
        from = player.id,
        to = table.map(targets, Util.IdMapper),
        arg = use.card.name,
        arg2 = guhuo.name,
      }
      room:doIndicate(player, targets)
    else
      room:sendLog{
        type = "#guhuo_no_target",
        from = player.id,
        arg = use.card.name,
        arg2 = guhuo.name,
      }
    end

    local canuse = true
    local players = table.filter(room.alive_players, function(p)
      return p:getHandcardNum() > player:getHandcardNum()
    end)
    if #players > 0 then
      local questioners = {}
      for _, p in ipairs(players) do
        if p:hasSkill("huifen") then
          table.insert(questioners, p)
          room:sendLog{
            type = "#Choice",
            from = p.id,
            arg = "question",
            toast = true,
          }
        end
      end
      local others = table.filter(players, function (p)
        return not table.contains(questioners, p)
      end)
      if #others > 0 then
        local result = room:askToJointChoice(player, {
          players = others,
          choices = { "noquestion", "question" },
          skill_name = guhuo.name,
          prompt = "#guhuo-ask::"..player.id..":"..use.card.name,
          send_log = true,
        })
        for _, p in ipairs(others) do
          if result[p] == "question" then
            table.insert(questioners, p)
          end
        end
      end
      player:showCards(card_id)
      if use.card.name == Fk:getCardById(card_id).name then
        room:setCardEmotion(card_id, "judgegood")
        for _, p in ipairs(questioners) do
          if not p.dead then
            room:loseHp(p, 1, guhuo.name, p)
          end
          room:handleAddLoseSkills(p, "huifen")
        end
      else
        canuse = false
        room:setCardEmotion(card_id, "judgebad")
        players = table.filter(players, function (p)
          return not table.contains(questioners, p)
        end)
        room:sortByAction(players)
        for _, p in ipairs(players) do
          if not player.dead and not p:isKongcheng() then
            local card = room:askToCards(p, {
              min_num = 1,
              max_num = 1,
              include_equip = false,
              skill_name = guhuo.name,
              prompt = "#ofl_ex__guhuo-give:"..player.id,
              cancelable = false,
            })
            room:obtainCard(player, card, false, fk.ReasonGive, p, guhuo.name)
          end
        end
      end
    end

    if canuse then
      use.card:addSubcard(card_id)
    else
      room:moveCardTo(card_id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, guhuo.name)
      return ""
    end
  end,
  enabled_at_play = function(self, player)
    return guhuo:withinBranchTimesLimit(player, "basic", Player.HistoryTurn) or
      guhuo:withinBranchTimesLimit(player, "trick", Player.HistoryTurn)
  end,
  enabled_at_response = function(self, player, response)
    return not response and (guhuo:withinBranchTimesLimit(player, "basic", Player.HistoryTurn) or
      guhuo:withinBranchTimesLimit(player, "trick", Player.HistoryTurn))
  end,
  enabled_at_nullification = function (self, player, data)
    return #player:getHandlyIds() > 0 and guhuo:withinBranchTimesLimit(player, "trick", Player.HistoryTurn)
  end
})

return guhuo
