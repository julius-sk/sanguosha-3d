local yonghuai = fk.CreateSkill {
  name = "yonghuai",
  dynamic_desc = function (self, player)
    local yonghuaiDeleted = player:getTableMark(self.name)
    if #yonghuaiDeleted > 0 then
      local str = {}
      for index, choice in ipairs{ "yonghuai_1", "yonghuai_2", "yonghuai_3" } do
        table.insert(str, table.contains(yonghuaiDeleted, index) and "<s>" .. Fk:translate(choice) .. "</s>" or Fk:translate(choice))
      end
      return "yonghuai_inner:" .. table.concat(str, "；")
    end
  end,
}

Fk:loadTranslationTable{
  ["yonghuai"] = "咏怀",
  [":yonghuai"] = "出牌阶段限一次，你可以弃置一张牌，若此牌的类型为：<br>"..
  "基本牌，你摸两张牌，然后本回合基本牌不计入手牌上限；<br>"..
  "锦囊牌，视为使用一张普通锦囊牌，且可以增加或减少一个目标（目标数至少为1）；<br>"..
  "装备牌，观看牌堆顶三张牌，获得其中一张，将其余牌以任意顺序置于牌堆顶或牌堆底。",

  [":yonghuai_inner"] = "出牌阶段限一次，你可以弃置一张牌，若此牌的类型为：{1}。",

  ["yonghuai_1"] = "基本牌，你摸两张牌，然后本回合基本牌不计入手牌上限",
  ["yonghuai_2"] = "锦囊牌，视为使用一张普通锦囊牌，且可以增加或减少一个目标（目标数至少为1）",
  ["yonghuai_3"] = "装备牌，观看牌堆顶三张牌，获得其中一张，将其余牌以任意顺序置于牌堆顶或牌堆底。",
  ["#yonghuai"] = "咏怀：弃一张牌，根据类别执行效果",
  ["#yonghuai_on"] = "咏怀：弃置%arg",
  ["#yonghuai-use"] = "咏怀：视为使用一张普通锦囊牌",
  ["#yonghuai-choose"] = "咏怀：你可以为%arg增加或减少一个目标",
  ["#yonghuai-prey"] = "咏怀：获得其中一张，其余牌以任意顺序置于牌堆顶或牌堆底",
  ["yonghuai1"] = "（基本牌）摸两张牌，本回合基本牌不计入手牌上限",
  ["yonghuai2"] = "（锦囊牌）视为使用一张普通锦囊牌，且可以增加或减少一个目标",
  ["yonghuai3"] = "（装备牌）观看牌堆顶三张牌，获得其中一张，其余以任意顺序置于牌堆",

  ["$yonghuai1"] = "吾言鄙钝，唯略抒吾怀耳。",
  ["$yonghuai2"] = "自正始年来，时风如此，复何多论。",
}

yonghuai:addEffect("active", {
  anim_type = "drawcard",
  prompt = function (self, player, selected_cards)
    if #selected_cards == 0 then
      return "#yonghuai"
    else
      return "#yonghuai_on:::" .. "yonghuai_" .. Fk:getCardById(selected_cards[1]).type
    end
  end,
  card_num = 1,
  include_equip = true,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(yonghuai.name, Player.HistoryPhase) == 0
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and not player:prohibitDiscard(to_select) and not table.contains(player:getTableMark(yonghuai.name), Fk:getCardById(to_select).type)
  end,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local type = Fk:getCardById(effect.cards[1]).type
    room:throwCard(effect.cards, yonghuai.name, player, player)
    if player.dead then return end
    if type == Card.TypeBasic then
      room:setPlayerMark(player, "yonghuai-turn", 1)
      player:drawCards(2, yonghuai.name)
    elseif type == Card.TypeTrick then
      room:askToUseVirtualCard(player, {
        name = player:getViewAsCardNames(yonghuai.name, Fk:getAllCardNames("t")),
        skill_name = yonghuai.name,
        prompt = "#yonghuai-use",
        cancelable = true,
      })
    elseif type == Card.TypeEquip then
      local cards = room:getNCards(3)
      local card = room:askToChooseCards(player, {
        target = player,
        min = 1,
        max = 1,
        flag = { card_data = { { "Top", cards } } },
        skill_name = yonghuai.name,
        prompt = "#yonghuai-prey",
      })
      room:moveCardTo(card, Player.Hand, player, fk.ReasonJustMove, yonghuai.name, nil, false, player)
      if player.dead then return end
      cards = table.filter(cards, function (id)
        return table.contains(room.draw_pile, id)
      end)
      if #cards == 0 then return end
      room:askToGuanxing(player, {
        cards = cards,
        skill_name = yonghuai.name,
      })
    end
  end,
})

yonghuai:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    if player:getMark("yonghuai-turn") > 0 then
      return card.type == Card.TypeBasic
    end
  end,
})

yonghuai:addEffect(fk.AfterCardTargetDeclared, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and
      table.contains(data.card.skillNames, yonghuai.name) and
      (#data:getExtraTargets() > 0 or #data.tos > 1)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = data:getExtraTargets()
    if #data.tos > 1 then
      table.insertTableIfNeed(targets, data.tos)
    end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#yonghuai-choose:::" .. data.card:toLogString(),
      skill_name = yonghuai.name,
      cancelable = true,
      no_indicate = false,
      target_tip_name = "addandcanceltarget_tip",
      extra_data = table.map(data.tos, Util.IdMapper),
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    if table.contains(data.tos, to) then
      data:removeTarget(to)
    else
      data:addTarget(to)
      room:sendLog{
        type = "#AddTargetsBySkill",
        from = player.id,
        to = { to.id },
        arg = yonghuai.name,
        arg2 = data.card:toLogString(),
      }
    end
  end,
})

return yonghuai
