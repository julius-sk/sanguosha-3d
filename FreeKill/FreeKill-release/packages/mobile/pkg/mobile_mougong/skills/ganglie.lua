
local ganglie = fk.CreateSkill({
  name = "mou__ganglie",
})

Fk:loadTranslationTable{
  ["mou__ganglie"] = "刚烈",
  [":mou__ganglie"] = "当你受到伤害后，你可以选择一项：1.弃置你或伤害来源的一张牌，若此牌为黑色，执行选项2；"..
  "2.对伤害来源造成1点伤害，若你与其手牌数相同，执行选项1。",

  ["#mou__ganglie-choice"] = "刚烈：%dest 对你造成伤害，你可以选择一项",
  ["mou__ganglie_discard"] = "弃置你或 %dest 一张牌",
  ["mou__ganglie_damage"] = "对 %dest 造成1点伤害",
  ["#mou__ganglie-choose"] = "刚烈：弃置你或 %dest 一张牌，若此牌为黑色，执行选项2",

  ["$mou__ganglie1"] = "一军之帅，岂惧暗箭之伤。",
  ["$mou__ganglie2"] = "宁陨沙场，不容折侮。",
}

ganglie:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(ganglie.name) and
      data.from and not data.from.dead
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = { "mou__ganglie_damage::"..data.from.id }
    if table.find(player:getCardIds("he"), function (id)
      return not player:prohibitDiscard(id)
    end) or
    table.find(data.from:getCardIds("he"), function (id)
      return not player:prohibitDiscard(id)
    end) then
      table.insert(choices, 1, "mou__ganglie_discard::"..data.from.id)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = { "mou__ganglie_discard::"..data.from.id, "mou__ganglie_damage::"..data.from.id },
      skill_name = ganglie.name,
      prompt = "#mou__ganglie-choice::"..data.from.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    while not player.dead and not data.from.dead do
      if choice:startsWith("mou__ganglie_discard") then
        local targets = {}
        if table.find(player:getCardIds("he"), function (id)
          return not player:prohibitDiscard(id)
        end) then
          table.insert(targets, player)
        end
        if table.find(data.from:getCardIds("he"), function (id)
          return not player:prohibitDiscard(id)
        end) then
          table.insertIfNeed(targets, data.from)
        end
        if #targets == 0 then return end
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = targets,
          skill_name = ganglie.name,
          prompt = "#mou__ganglie-choose::"..data.from.id,
          cancelable = false,
        })[1]
        local yes = false
        if to == player then
          local card = room:askToDiscard(player, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = ganglie.name,
            cancelable = false,
          })
          yes = Fk:getCardById(card[1]).color == Card.Black
        else
          local id = room:askToChooseCard(player, {
            target = to,
            flag = "he",
            skill_name = ganglie.name,
          })
          yes = Fk:getCardById(id).color == Card.Black
          room:throwCard(id, ganglie.name, to, player)
        end
        if yes then
          choice = "mou__ganglie_damage::"..data.from.id
        else
          return
        end
      else
        room:damage{
          from = player,
          to = data.from,
          damage = 1,
          skillName = ganglie.name,
        }
        if player:getHandcardNum() == data.from:getHandcardNum() then
          choice = "mou__ganglie_discard::"..data.from.id
        else
          return
        end
      end
    end
  end,
})

return ganglie
