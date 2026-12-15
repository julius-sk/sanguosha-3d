
local yijue = fk.CreateSkill{
  name = "ty_m__yijue",
}

Fk:loadTranslationTable{
  ["ty_m__yijue"] = "义绝",
  [":ty_m__yijue"] = "出牌阶段限一次，你可以令一名其他角色展示一张手牌。"..
  "若此牌为红色，你获得之，然后你可以令其回复1点体力；"..
  "若此牌黑色，本回合其非锁定技失效且不能使用或打出手牌，你本回合使用<font color='red'>♥</font>【杀】对其造成的伤害+1。",

  ["#ty_m__yijue"] = "义绝：令一名角色展示一张手牌",
  ["@@ty_m__yijue-turn"] = "义绝",
  ["#ty_m__yijue-show"] = "义绝：请展示一张手牌",
  ["#ty_m__yijue-recover"] = "义绝：是否令 %dest 回复1点体力？",

  ["$ty_m__yijue1"] = "关某，向来恩怨分明！",
  ["$ty_m__yijue2"] = "恩已断，义当绝！",
}

yijue:addEffect("active", {
  anim_type = "offensive",
  card_num = 0,
  target_num = 1,
  prompt = "#ty_m__yijue",
  can_use = function(self, player)
    return player:usedEffectTimes(yijue.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select)
    return to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = yijue.name,
      prompt = "#ty_m__yijue-show",
      cancelable = false,
    })[1]
    target:showCards(card)
    if target.dead then return end
    if Fk:getCardById(card).color == Card.Black then
      room:addTableMark(target, "@@ty_m__yijue-turn", player)
      room:addPlayerMark(target, MarkEnum.UncompulsoryInvalidity .. "-turn")
    else
      if player.dead then return end
      if table.contains(target:getCardIds("h"), card) then
        room:obtainCard(player, card, true, fk.ReasonPrey, player, yijue.name)
      end
      if not player.dead and not target.dead and target:isWounded() and
        room:askToSkillInvoke(player, {
          skill_name = yijue.name,
          prompt = "#ty_m__yijue-recover::"..target.id,
        }) then
        room:recover{
          who = target,
          num = 1,
          recoverBy = player,
          skillName = yijue.name,
        }
      end
    end
  end,
})

yijue:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    if player:getMark("@@ty_m__yijue-turn") ~= 0 then
      local subcards = card:isVirtual() and card.subcards or { card.id }
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
  prohibit_response = function(self, player, card)
    if player:getMark("@@ty_m__yijue-turn") ~= 0 then
      local subcards = card:isVirtual() and card.subcards or { card.id }
      return #subcards > 0 and
        table.every(subcards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
    end
  end,
})

yijue:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and
      data.card and data.card.trueName == "slash" and data.card.suit == Card.Heart and
      table.contains(data.to:getTableMark("@@ty_m__yijue-turn"), player)
  end,
  on_use = function(self, event, target, player, data)
    local n = #table.filter(data.to:getTableMark("@@ty_m__yijue-turn"), function (p)
      return p == player
    end)
    data:changeDamage(n)
  end,
})

return yijue
