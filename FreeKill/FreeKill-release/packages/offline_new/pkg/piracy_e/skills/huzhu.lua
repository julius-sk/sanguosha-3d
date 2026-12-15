local huzhu = fk.CreateSkill {
  name = "ofl__huzhu",
}

Fk:loadTranslationTable{
  ["ofl__huzhu"] = "护主",
  [":ofl__huzhu"] = "当一名角色受到伤害后，你可以摸一张牌，然后交给其一张牌。",

  ["#ofl__huzhu-self"] = "护主：你可以摸一张牌",
  ["#ofl__huzhu-invoke"] = "护主：你可以摸一张牌，然后交给 %dest 一张牌",
  ["#ofl__huzhu-give"] = "护主：请交给 %dest 一张牌",
}

huzhu:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(huzhu.name)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    if target == player then
      return room:askToSkillInvoke(player, {
        skill_name = huzhu.name,
        prompt = "#ofl__huzhu-self",
      })
    elseif room:askToSkillInvoke(player, {
      skill_name = huzhu.name,
      prompt = "#ofl__huzhu-invoke::"..target.id,
    }) then
      event:setCostData(self, {tos = {target}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, huzhu.name)
    if target == player or player:isNude() or player.dead or target.dead then return end
    local card = room:askToCards(player, {
      skill_name = huzhu.name,
      min_num = 1,
      max_num = 1,
      prompt = "#ofl__huzhu-give::"..target.id,
      include_equip = true,
      cancelable = false,
    })
    room:moveCardTo(card, Card.PlayerHand, target, fk.ReasonGive, huzhu.name, nil, true, player)
  end,
})

return huzhu
