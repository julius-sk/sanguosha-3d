
local hupo = fk.CreateSkill {
  name = "mini__hupo",
  max_branches_use_time = {
    ["mini__hupo1"] = {
      [Player.HistoryPhase] = 1,
    },
    ["mini__hupo2"] = {
      [Player.HistoryPhase] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["mini__hupo"] = "虎魄",
  [":mini__hupo"] = "出牌阶段各限一次，你可以展示你与一名其他角色的手牌，然后你选择一项：" ..
  "1.弃置你与其均拥有的一个牌名的所有手牌；2.弃置其一张你没有的牌名的手牌。",

  ["#mini__hupo"] = "虎魄：展示你与一名角色所有手牌，然后弃置一种牌",
  ["mini__hupo1"] = "弃置双方一个牌名的所有牌",
  ["mini__hupo2"] = "弃置其一张你没有的牌名的牌",
  ["#mini__hupo1-discard"] = "虎魄：选择要弃置的牌名",
  ["#mini__hupo2-discard"] = "虎魄：弃置 %dest 一张牌",

  ["$mini__hupo1"] = "虎胆随毅魄，纵敌百万亦可破。",
  ["$mini__hupo2"] = "子龙当阳兆龙魂，吾于长坂显虎魄！",
}

hupo:addEffect("active", {
  anim_type = "offensive",
  card_num = 0,
  target_num = 1,
  prompt = "#mini__hupo",
  can_use = function(self, player)
    return #player:getTableMark("mini__hupo-phase") < 2
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    ---@type string
    local skillName = hupo.name
    local player = effect.from
    local target = effect.tos[1]
    if not player:isKongcheng() then
      player:showCards(player:getCardIds("h"))
    end
    if not target:isKongcheng() and target:isAlive() then
      target:showCards(target:getCardIds("h"))
    end
    if not (player:isAlive() and target:isAlive()) then return end
    local choices = {}
    if not (player:isKongcheng() and target:isKongcheng()) and
      hupo:withinBranchTimesLimit(player, "mini__hupo1", Player.HistoryPhase) and
      table.find(target:getCardIds("h"), function(id)
        return table.find(player:getCardIds("h"), function(id2)
          return Fk:getCardById(id).trueName == Fk:getCardById(id2).trueName
        end) ~= nil
      end) then
      table.insert(choices, "mini__hupo1")
    end
    local cards = table.filter(target:getCardIds("h"), function(id)
      return not table.find(player:getCardIds("h"), function(id2)
        return Fk:getCardById(id).trueName == Fk:getCardById(id2).trueName
      end)
    end)
    if #cards > 0 and
      hupo:withinBranchTimesLimit(player, "mini__hupo2", Player.HistoryPhase) then
      table.insert(choices, "mini__hupo2")
    end
    if #choices == 0 then return end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = skillName,
    })
    player:addSkillBranchUseHistory(hupo.name, choice, 1)
    if choice == "mini__hupo1" then
      choices = {}
      for _, id in ipairs(target:getCardIds("h")) do
        if table.find(player:getCardIds("h"), function (id2)
          return Fk:getCardById(id).trueName == Fk:getCardById(id2).trueName
        end) then
          table.insertIfNeed(choices, Fk:getCardById(id).trueName)
        end
      end
      choice = room:askToChoice(player, {
        choices = choices,
        skill_name = skillName,
        prompt = "#mini__hupo1-discard",
      })
      local moves = {}
      local ids = table.filter(player:getCardIds("h"), function(id)
        return Fk:getCardById(id).trueName == choice and not player:prohibitDiscard(id)
      end)
      if #ids > 0 then
        table.insert(moves, {
          ids = ids,
          from = player,
          toArea = Card.DiscardPile,
          moveReason = fk.ReasonDiscard,
          skillName = skillName,
          proposer = player,
          moveVisible = true,
        })
      end
      ids = table.filter(target:getCardIds("h"), function(id)
        return Fk:getCardById(id).trueName == choice
      end)
      if #ids > 0 then
        table.insert(moves, {
          ids = ids,
          from = target,
          toArea = Card.DiscardPile,
          moveReason = fk.ReasonDiscard,
          skillName = skillName,
          proposer = player,
          moveVisible = true,
        })
      end
      room:moveCards(table.unpack(moves))
    else
      local card = room:askToChooseCard(player, {
        target = target,
        flag = { card_data = {{ target:toLogString(), cards }} },
        skill_name = hupo.name,
        prompt = "#mini__hupo2-discard::" .. target.id,
      })
      room:throwCard(card, hupo.name, target, player)
    end
  end,
})

return hupo
