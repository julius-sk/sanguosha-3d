
local jiayin = fk.CreateSkill{
  name = "jiayin",
}

Fk:loadTranslationTable{
  ["jiayin"] = "笳音",
  [":jiayin"] = "出牌阶段限一次，你可以令所有角色同时展示一张手牌，然后你弃置其中可以点亮乐谱的牌，获得其余牌。",

  ["#jiayin"] = "笳音：令所有角色展示一张手牌，你弃置其中可以点亮乐谱的牌，获得其余牌",
  ["#jiayin-show"] = "笳音：请展示一张手牌",

  ["$jiayin1"] = "宫商角清徵羽变~",
  ["$jiayin2"] = "比起音律练习，我更喜欢你！",
}

jiayin:addEffect("active", {
  anim_type = "control",
  prompt = "#jiayin",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(jiayin.name, Player.HistoryPhase) == 0 and
      table.find(Fk:currentRoom().alive_players, function (p)
        return not p:isKongcheng()
      end)
  end,
  card_filter = Util.FalseFunc,
  on_cost = function(self, player, data)
    return { tos = player.room:getAlivePlayers() }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.filter(room:getAlivePlayers(), function(p)
      return not p:isKongcheng()
    end)
    local result = room:askToJointCards(player, {
      players = targets,
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = jiayin.name,
      prompt = "#jiayin-show",
      cancelable = false,
    })
    for _, p in ipairs(targets) do
      local id = result[p][1]
      if table.contains(p:getCardIds("h"), id) then
        p:showCards(id)
      end
    end
    if player.dead then return end
    local cards = {}
    for _, p in ipairs(targets) do
      local id = result[p][1]
      if id and table.contains(p:getCardIds("h"), id) and
        not player:prohibitDiscard(id) and
        table.find(player:getTableMark("@[bianqin]"), function (v)
          for i = 1, #v.score do
            if v.score:sub(i, i) == tostring(Fk:getCardById(id):getMark("@bianqin-turn")) and v.record:sub(i, i) ~= "0" then
              return true
            end
          end
        end) then
        table.insertIfNeed(cards, id)
      end
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonDiscard, jiayin.name, nil, true, player)
      if player.dead then return end
    end
    local cards2 = {}
    for _, p in ipairs(targets) do
      if p ~= player then
        local id = result[p][1]
        if id and table.contains(p:getCardIds("h"), id) and not table.contains(cards, id) then
          table.insertIfNeed(cards2, id)
        end
      end
    end
    if #cards2 > 0 then
      room:moveCardTo(cards2, Card.PlayerHand, player, fk.ReasonPrey, jiayin.name, nil, true, player)
    end
  end,
})

return jiayin
