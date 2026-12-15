
local wushuo = fk.CreateSkill {
  name = "wushuo",
}

Fk:loadTranslationTable{
  ["wushuo"] = "舞槊",
  [":wushuo"] = "当你使用【杀】或成为【杀】的目标后，你可以令此【杀】的使用者本回合攻击范围+1或-1。若此时其攻击范围：<br>"..
  "小于1，你回复1点体力且此技能本回合失效；<br>等于1，你摸两张牌；<br>等于2，你从牌堆获得一张不计次数及手牌上限的【杀】；<br>"..
  "等于3，你可以移动场上一张牌；<br>大于3，你对一名角色造成1点火焰伤害且此技能本回合失效。",

  ["#wushuo-invoke"] = "舞槊：你可以令 %dest 本回合攻击范围+1或-1，然后根据其攻击范围执行效果",
  ["#wushuo-move"] = "舞槊：你可以移动场上一张牌",
  ["#wushuo-damage"] = "舞槊：对一名角色造成1点火焰伤害",
  ["@wushuo-turn"] = "攻击范围",
  ["@@wushuo-inhand"] = "舞槊",

  ["$wushuo1"] = "得公亲传，彰其武威。",
  ["$wushuo2"] = "灵彩武动，娇影摇曳。",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "+1", "-1" },
      skill_name = wushuo.name,
      prompt = "#wushuo-invoke::"..data.from.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { data.from }, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:setPlayerMark(data.from, "wushuo-turn", data.from:getMark("wushuo-turn") + (choice == "+1" and 1 or -1))
    if data.from:getMark("wushuo-turn") > 0 then
      room:setPlayerMark(data.from, "@wushuo-turn", "+"..data.from:getMark("wushuo-turn"))
    elseif data.from:getMark("wushuo-turn") < 0 then
      room:setPlayerMark(data.from, "@wushuo-turn", "-"..-data.from:getMark("wushuo-turn"))
    end
    local n = data.from:getAttackRange()
    if n < 1 then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = wushuo.name,
      }
      room:invalidateSkill(player, wushuo.name, "-turn")
    elseif n == 1 then
      player:drawCards(2, wushuo.name)
    elseif n == 2 then
      local cards = table.filter(room.draw_pile, function (id)
        return Fk:getCardById(id).trueName == "slash"
      end)
      if #cards > 0 then
        room:moveCardTo(room:tableRandomPick(cards), Card.PlayerHand, player, fk.ReasonJustMove, wushuo.name, nil, false, player,
          "@@wushuo-inhand")
      end
    elseif n == 3 then
      if #room:canMoveCardInBoard() > 0 then
        local targets = room:askToChooseToMoveCardInBoard(player, {
          prompt = "#wushuo-move",
          skill_name = wushuo.name,
          cancelable = true,
        })
        if #targets == 2 then
          room:askToMoveCardInBoard(player, {
            target_one = targets[1],
            target_two = targets[2],
            skill_name = wushuo.name,
          })
        end
      end
    elseif n > 3 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getAlivePlayers(false),
        skill_name = wushuo.name,
        prompt = "#wushuo-damage",
        cancelable = false,
      })[1]
      room:damage{
        from = player,
        to = to,
        damage = 1,
        damageType = fk.FireDamage,
        skillName = wushuo.name,
      }
      room:invalidateSkill(player, wushuo.name, "-turn")
    end
  end,
}

wushuo:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wushuo.name) and
      data.card.trueName == "slash" and data.firstTarget
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

wushuo:addEffect(fk.TargetConfirmed, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wushuo.name) and
      data.card.trueName == "slash" and
      data.from and not data.from.dead
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

wushuo:addEffect("atkrange", {
  correct_func = function (self, from, to)
    return from:getMark("wushuo-turn")
  end,
})

wushuo:addEffect(fk.PreCardUse, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card:getMark("@@wushuo-inhand") > 0
  end,
  on_refresh = function (self, event, target, player, data)
    data.extraUse = true
  end,
})

wushuo:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card, to)
    return card and card:getMark("@@wushuo-inhand") > 0
  end,
})

wushuo:addEffect("maxcards", {
  exclude_from = function (self, player, card)
    return card:getMark("@@wushuo-inhand") > 0
  end,
})

return wushuo
