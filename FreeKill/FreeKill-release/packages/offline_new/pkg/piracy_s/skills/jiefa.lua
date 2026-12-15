
local jiefa = fk.CreateSkill {
  name = "ofl__jiefa",
}

Fk:loadTranslationTable{
  ["ofl__jiefa"] = "竭伐",
  [":ofl__jiefa"] = "你使用伤害牌指定唯一目标时，你可以选择一项：<br>"..
  "1.若其体力值大于存活角色数，此牌可以额外指定一个目标；<br>"..
  "2.若你的体力上限小于其，你可以令此牌额外结算一次。<br>"..
  "乘势：你将体力回复至上限或将手牌摸至上限。<br>"..
  "背水：你失去X点体力上限（X为你背水次数）。",

  ["ofl__jiefa_target"] = "额外指定一个目标",
  ["ofl__jiefa_time"] = "令此牌额外结算一次",
  ["ofl__jiefa_beishui"] = "背水：失去%arg点体力上限",
  ["#ofl__jiefa-choose"] = "竭伐：为此%arg额外指定一个目标",
  ["ofl__jiefa_recover"] = "回复体力至上限",
  ["ofl__jiefa_draw"] = "摸牌至上限",
}

jiefa:addEffect(fk.TargetSpecifying, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(jiefa.name) and
      data.card.is_damage_card and data:isOnlyTarget(data.to) and
      ((data.to.hp > #player.room.alive_players and #data:getExtraTargets() > 0) or
      player.maxHp < data.to.maxHp)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = {}
    if data.to.hp > #player.room.alive_players and #data:getExtraTargets() > 0 then
      table.insert(choices, "ofl__jiefa_target")
    end
    if player.maxHp < data.to.maxHp then
      table.insert(choices, "ofl__jiefa_time")
    end
    if #choices > 1 then
      table.insert(choices, "ofl__jiefa_beishui:::"..(1 + player:getMark(jiefa.name)))
    end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = jiefa.name,
      all_choices = { "ofl__jiefa_target", "ofl__jiefa_time", "ofl__jiefa_beishui:::"..(1 + player:getMark(jiefa.name)), "Cancel" },
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if data.to.hp > #player.room.alive_players and #data:getExtraTargets() > 0 and player.maxHp < data.to.maxHp then
      local choice = room:askToChoice(player, {
        choices = { "ofl__jiefa_recover", "ofl__jiefa_draw" },
        skill_name = jiefa.name,
      })
      if choice == "ofl__jiefa_recover" then
        if player:isWounded() then
          room:recover{
            who = player,
            num = player:getLostHp(),
            recoverBy = player,
            skillName = jiefa.name,
          }
        end
      else
        if player:getMaxCards() > player:getHandcardNum() then
          player:drawCards(player:getMaxCards() - player:getHandcardNum(), jiefa.name)
        end
      end
    end
    local choice = event:getCostData(self).choice
    if choice:startsWith("ofl__jiefa_beishui") and not player.dead then
      room:addPlayerMark(player, jiefa.name, 1)
      room:changeMaxHp(player, -player:getMark(jiefa.name))
    end
    if choice ~= "ofl__jiefa_time" and not player.dead then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = data:getExtraTargets(),
        skill_name = jiefa.name,
        prompt = "#ofl__jiefa-choose:::"..data.card:toLogString(),
        cancelable = false,
      })
      if #to > 0 then
        data:addTarget(to[1])
      end
    end
    if choice ~= "ofl__jiefa_target" then
      data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
    end
  end,
})

return jiefa
