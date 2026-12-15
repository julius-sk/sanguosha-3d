
local feijing = fk.CreateSkill {
  name = "ofl_shi__feijing",
}

Fk:loadTranslationTable{
  ["ofl_shi__feijing"] = "飞径",
  [":ofl_shi__feijing"] = "你可以将伤害类锦囊牌当【杀】使用或打出。你使用【杀】指定唯一目标时，"..
  "你可以选择你与其之间的一条<a href='#PathDesc'>路径</a>，此路径上的所有角色依次展示一张手牌，"..
  "然后你选择一种颜色，展示此颜色牌的角色弃置展示的牌并成为此【杀】的额外目标，你获得未被弃置的展示牌。",

  ["#ofl_shi__feijing-show"] = "飞径：请展示一张手牌",
  ["#ofl_shi__feijing-choice"] = "飞径：选择一种颜色，弃置该颜色的展示牌并使其成为【杀】额外目标，你获得其余展示牌",

  ["$ofl_shi__feijing1"] = "吔，可知我军中飞燕的厉害！",
  ["$ofl_shi__feijing2"] = "怪汝时运不济，栽在我的手里。",
  ["$ofl_shi__feijing3"] = "家家皆掠，鸡犬不留！",
  ["$ofl_shi__feijing4"] = "我要看到赤地千里，荒无人烟。",
}

feijing:addEffect("viewas", {
  audio_index = { 1, 2 },
  pattern = "slash",
  prompt = "#feijing",
  handly_pile = true,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and Fk:getCardById(to_select).type == Card.TypeTrick and
      Fk:getCardById(to_select).damage_type ~= nil
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local slash = Fk:cloneCard("slash")
    slash:addSubcard(cards[1])
    slash.skillName = feijing.name
    return slash
  end,
})

feijing:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  audio_index = { 3, 4 },
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(feijing.name) and
      data.firstTarget and data.card.trueName == "slash" and
      data:isOnlyTarget(data.to) and
      (
        (player:getNextAlive() ~= data.to and player:getNextAlive() ~= player) or
        (data.to:getNextAlive() ~= player and data.to:getNextAlive() ~= data.to)
      )
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#choose_path",
      prompt = "#feijing-choosePath::" .. data.to.id,
      extra_data = { pathTarget = data.to.id },
    })
    if success and dat and dat.interaction then
      event:setCostData(self, { choice = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local targets = {}
    if choice == "clockwise" then
      local curPlayer = data.to
      for _ = 1, #room.alive_players do
        curPlayer = curPlayer:getNextAlive()
        if curPlayer == player then
          break
        end
        room:doIndicate(player, { curPlayer })
        table.insert(targets, curPlayer)
      end
    elseif choice == "anticlockwise" then
      local curPlayer = player
      for _ = 1, #room.alive_players do
        curPlayer = curPlayer:getNextAlive()
        if curPlayer == data.to then
          break
        end
        room:doIndicate(player, { curPlayer })
        table.insert(targets, curPlayer)
      end
    end
    room:sortByAction(targets)
    local results, colors = {}, {}
    for _, p in ipairs(targets) do
      if not p:isKongcheng() then
        local card = room:askToCards(p, {
          min_num = 1,
          max_num = 1,
          include_equip = false,
          prompt = "#ofl_shi__feijing-show",
          skill_name = feijing.name,
          cancelable = false,
        })
        results[p] = card[1]
        table.insertIfNeed(colors, Fk:getCardById(card[1]):getColorString())
        p:showCards(card)
      end
    end
    if player.dead or #colors == 0 then return end
    choice = room:askToChoice(player, {
      choices = { "black", "red" },
      skill_name = feijing.name,
      prompt = "#ofl_shi__feijing-choice",
    })
    for p, id in pairs(results) do
      if not p.dead then
        if Fk:getCardById(id):getColorString() == choice then
          room:doIndicate(player, { p })
          if table.contains(p:getCardIds("h"), id) and not p:prohibitDiscard(id) then
            room:throwCard(id, feijing.name, p, p)
          end
          if not p.dead then
            data:addTarget(p)
            data.extra_data = data.extra_data or {}
            data.extra_data.ofl_shi__feijing = data.extra_data.ofl_shi__feijing or {}
            data.extra_data.ofl_shi__feijing[p] = true
          end
        end
      end
    end
    if player.dead then return end
    local cards = {}
    for p, id in pairs(results) do
      if not p.dead then
        if Fk:getCardById(id):getColorString() ~= choice and table.contains(p:getCardIds("h"), id) then
          table.insertIfNeed(cards, id)
        end
      end
    end
    if #cards > 0 then
      room:moveCardTo(cards, Card.PlayerHand, player, fk.ReasonPrey, feijing.name, nil, true, player)
    end
  end,
})

return feijing
