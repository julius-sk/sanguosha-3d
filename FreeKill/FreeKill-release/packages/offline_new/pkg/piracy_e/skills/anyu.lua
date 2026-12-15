local anyu = fk.CreateSkill {
  name = "mrss__anyu",
}

Fk:loadTranslationTable{
  ["mrss__anyu"] = "暗域",
  [":mrss__anyu"] = "准备阶段，你可以消耗任意点能量，令场上等量的装备失效并获得以下效果，直到回合结束。若失效的牌为：<br>"..
  "武器，你额外执行一个摸牌阶段；<br>防具，你额外执行一个出牌阶段；<br>坐骑，你的基本牌额外结算一次。",

  ["#mrss__anyu-choose"] = "暗域：消耗1点能量，令场上一张装备失效，根据类别你获得额外效果",
  ["@mrss__anyu-turn"] = "失效",
}

local U = require "packages.offline_new.ofl_util"

anyu:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(anyu.name) and player.phase == Player.Start and
      table.find(player.room.alive_players, function (p)
        return #p:getCardIds("e") > 0
      end) and
      player:getMark("@!mrss_energy") > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return #p:getCardIds("e") > 0
    end)
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = anyu.name,
      prompt = "#mrss__anyu-choose",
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
    local cards, subtypes = {}, {}
    while player:getMark("@!mrss_energy") > 0 do
      local ids = table.filter(to:getCardIds("e"), function (id)
        return not table.contains(cards, id)
      end)
      local card = room:askToChooseCard(player, {
        target = to,
        flag = { card_data = { { "$Equip", ids } } },
        skill_name = anyu.name,
      })
      U.costEnergy(player, 1, "mrss")
      table.insert(cards, card)
      room:addTableMarkIfNeed(to, "mrss__anyu-turn", card)
      room:addTableMarkIfNeed(to, "@mrss__anyu-turn", Fk:translate(Fk:getCardById(card).name))
      table.insertIfNeed(subtypes, Fk:getCardById(card).sub_type)
      if player:getMark("@!mrss_energy") == 0 then break end
      local targets = table.filter(room.alive_players, function (p)
        return table.find(p:getCardIds("e"), function (id)
          return not table.contains(cards, id)
        end) ~= nil
      end)
      if #targets == 0 then
        break
      end
      to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = anyu.name,
        prompt = "#mrss__anyu-choose",
        cancelable = true,
      })
      if #to > 0 then
        to = to[1]
      else
        break
      end
    end
    if table.contains(subtypes, Card.SubtypeArmor) then
      player:gainAnExtraPhase(Player.Play, anyu.name, true)
    end
    if table.contains(subtypes, Card.SubtypeWeapon) then
      player:gainAnExtraPhase(Player.Draw, anyu.name, true)
    end
    if table.contains(subtypes, Card.SubtypeOffensiveRide) or table.contains(subtypes, Card.SubtypeDefensiveRide) then
      room:setPlayerMark(player, "mrss__anyu_buff-turn", 1)
    end
  end,
})

anyu:addEffect(fk.CardUsing, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("mrss__anyu_buff-turn") > 0 and data.card.type == Card.TypeBasic
  end,
  on_refresh = function (self, event, target, player, data)
    data.additionalEffect = (data.additionalEffect or 0) + 1
  end,
})

anyu:addEffect("invalidity", {
  invalidity_attackrange = function (self, player, card)
    return table.contains(player:getTableMark("mrss__anyu-turn"), card.id)
  end,
  invalidity_func = function (self, from, skill)
    return skill:isEquipmentSkill(from) and
      table.find(from:getTableMark("mrss__anyu-turn"), function (id)
        return table.contains(from:getCardIds("e"), id) and Fk:getCardById(id).name == skill:getSkeleton().attached_equip
      end)
  end,
})

return anyu
