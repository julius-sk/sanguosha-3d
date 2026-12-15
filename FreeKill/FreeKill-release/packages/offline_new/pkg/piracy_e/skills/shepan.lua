
local shepan = fk.CreateSkill {
  name = "ofl_shi__shepan",
}

Fk:loadTranslationTable{
  ["ofl_shi__shepan"] = "慑叛",
  [":ofl_shi__shepan"] = "每回合限一次，当你成为伤害牌的目标后，你可以选择一项：1.摸一张牌；"..
  "2.将其一张手牌置于牌堆顶。然后若你与其手牌数相同，此牌对你无效。",

  ["$ofl_shi__shepan1"] = "贼寇来攻，积弩俱发破其攻势。",
  ["$ofl_shi__shepan2"] = "叛军欲出，引兵设伏灭其战意。",
}

shepan:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shepan.name) and
      data.from ~= player and data.card.is_damage_card and
      player:usedSkillTimes(shepan.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = { "draw1" }
    if not data.from:isKongcheng() then
      table.insert(choices, "shepan_put::"..data.from.id)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = shepan.name,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "draw1" then
      player:drawCards(1, shepan.name)
    else
      local id = room:askToChooseCard(player, {
        target = data.from,
        flag = "h",
        skill_name = shepan.name,
      })
      room:moveCardTo(id, Card.DrawPile, nil, fk.ReasonPut, shepan.name, nil, false, player)
    end
    if player:getHandcardNum() == data.from:getHandcardNum() then
      data:setNullified(player)
    end
  end,
})

return shepan
