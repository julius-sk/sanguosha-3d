local fengpo = fk.CreateSkill{
  name = "ofl__fengpo",
}

Fk:loadTranslationTable{
  ["ofl__fengpo"] = "凤魄",
  [":ofl__fengpo"] = "你的出牌阶段内限一次，当你使用【杀】或【决斗】指定一名角色为目标后，你可以展示其一张牌，然后选择一项："..
  "1.摸X张牌，令此牌伤害+1；2.摸一张牌，令此牌伤害+X（X为其手牌中含有与展示牌相同颜色牌的数量）。",

  ["#ofl__fengpo-invoke"] = "凤魄：你可以对 %dest 发动“凤魄”，展示其一张牌并选择一项",
  ["#ofl__fengpo-choice"] = "凤魄：根据其%arg手牌数执行一项",
  ["ofl__fengpo1"] = "摸X张牌，伤害+1",
  ["ofl__fengpo2"] = "摸一张牌，伤害+X",

  ["$ofl__fengpo1"] = "既上战场，自要助阵平贼！",
  ["$ofl__fengpo2"] = "有我相助，此战定能得胜！",
}

fengpo:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fengpo.name) and not data.to:isKongcheng() and
      (data.card.trueName == "slash" or data.card.trueName == "duel") and
      player.phase == Player.Play and player:usedSkillTimes(fengpo.name, Player.HistoryPhase) == 0
  end,
  on_cost = function(self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = fengpo.name,
      prompt = "#ofl__fengpo-invoke::"..data.to.id,
    }) then
      event:setCostData(self, { tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    data.extra_data = data.extra_data or {}
    data.extra_data.ofl__fengpo = player
    local card = room:askToChooseCard(player, {
      target = data.to,
      flag = "he",
      skill_name = fengpo.name,
    })
    local color = Fk:getCardById(card):getColorString()
    data.to:showCards(card)
    if player.dead then return end
    local choice = room:askToChoice(player, {
      choices = { "ofl__fengpo1", "ofl__fengpo2" },
      skill_name = fengpo.name,
      prompt = "#ofl__fengpo-choice:::"..color,
    })
    local n = #table.filter(data.to:getCardIds("h"), function (id)
      return Fk:getCardById(id):getColorString() == color
    end)
    if choice == "ofl__fengpo1" then
      data.additionalDamage = (data.additionalDamage or 0) + 1
      if n > 0 then
        player:drawCards(n, fengpo.name)
      end
    else
      if n > 0 then
        data.additionalDamage = (data.additionalDamage or 0) + n
      end
      player:drawCards(1, fengpo.name)
    end
  end,
})

return fengpo
