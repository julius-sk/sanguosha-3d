
local yinbing = fk.CreateSkill {
  name = "wzzz__yinbing",
  derived_piles = "yinbing",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__yinbing_1v2"
    else
      return "wzzz__yinbing_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__yinbing"] = "引兵",
  [":wzzz__yinbing"] = "游戏开始时或结束阶段，你可以将任意名攻击范围内包含你的其他角色各一张手牌置于你的武将牌上，"..
  "然后你可以将你的一张手牌置于武将牌上，称为“引兵”（至多两张）；当你受到【杀】或【决斗】造成的伤害后，你移去一张“引兵”牌。<br>"..
  "若为团队模式，删除时机“游戏开始时”。",

  [":wzzz__yinbing_1v2"] = "结束阶段，你可以将任意名攻击范围内包含你的其他角色各一张手牌置于你的武将牌上，"..
  "然后你可以将你的一张手牌置于武将牌上，称为“引兵”（至多两张）；当你受到【杀】或【决斗】造成的伤害后，你移去一张“引兵”牌。",
  [":wzzz__yinbing_role"] = "游戏开始时或结束阶段，你可以将任意名攻击范围内包含你的其他角色各一张手牌置于你的武将牌上，"..
  "然后你可以将你的一张手牌置于武将牌上，称为“引兵”（至多两张）；当你受到【杀】或【决斗】造成的伤害后，你移去一张“引兵”牌。",

  ["#wzzz__yinbing-choose"] = "引兵：你可以将任意任意名角色各一张手牌置为“引兵”牌",
  ["#wzzz__yinbing-ask"] = "引兵：你可以将一张手牌置为“引兵”牌",

  ["$wzzz__yinbing1"] = "我替主公抵挡一阵。",
  ["$wzzz__yinbing2"] = "你的对手，是我！",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:inMyAttackRange(player) and not p:isKongcheng()
    end)
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 10,
      targets = targets,
      skill_name = yinbing.name,
      prompt = "#wzzz__yinbing-choose",
      cancelable = true,
    })
    if #tos > 0 then
      room:sortByAction(tos)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if not player:hasSkill(yinbing.name, true) or #player:getPile("yinbing") > 1 then return end
      if not p:isKongcheng() then
        local card = room:askToChooseCard(player, {
          target = p,
          flag = "h",
          skill_name = yinbing.name,
        })
        player:addToPile("yinbing", card, false, yinbing.name)
      end
    end
    if player:hasSkill(yinbing.name, true) and #player:getPile("yinbing") < 2 and not player:isKongcheng() then
      local card = room:askToCards(player, {
        skill_name = yinbing.name,
        min_num = 1,
        max_num = 1,
        include_equip = false,
        prompt = "#wzzz__yinbing-ask",
        cancelable = true,
      })
      if #card > 0 then
        player:addToPile("yinbing", card, false, yinbing.name)
      end
    end
  end,
}

yinbing:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yinbing.name) and player.phase == Player.Finish and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:inMyAttackRange(player) and not p:isKongcheng()
      end)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

yinbing:addEffect(fk.GameStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(yinbing.name) and
      not (player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode")) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return p:inMyAttackRange(player) and not p:isKongcheng()
      end)
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

yinbing:addEffect(fk.Damaged, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yinbing.name) and #player:getPile("yinbing") > 0 and
      data.card and (data.card.trueName == "slash" or data.card.name == "duel")
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = player:getPile("yinbing")
    if #cards > 1 then
      cards = room:askToCards(player, {
        skill_name = yinbing.name,
        min_num = 1,
        max_num = 1,
        include_equip = false,
        pattern = ".|.|.|yinbing",
        prompt = "#yingbing-remove",
        expand_pile = "yinbing",
        cancelable = false,
      })
    end
    room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, yinbing.name, nil, true, player)
  end,
})

return yinbing
