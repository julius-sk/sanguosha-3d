
local jiange = fk.CreateSkill{
  name = "ofl__jiange",
}

Fk:loadTranslationTable{
  ["ofl__jiange"] = "剑歌",
  [":ofl__jiange"] = "每回合开始时，你可以摸一张牌并视为使用一张【杀】，然后你可以失去1点体力令额外结算一次。",

  ["#ofl__jiange-invoke"] = "剑歌：你可以摸一张牌并视为使用一张【杀】",
  ["#ofl__jiange-use"] = "剑歌：是否失去1点体力，令此【杀】额外结算一次？",
}

jiange:addEffect(fk.TurnStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jiange.name) and
      player:canUse(Fk:cloneCard("slash"), { bypass_times = true })
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local use = room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = jiange.name,
      prompt = "#ofl__jiange-invoke",
      cancelable = true,
      extra_data = {
        bypass_times = true,
        extraUse = true,
      },
      skip = true,
    })
    if use then
      event:setCostData(self, {extra_data = use})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = event:getCostData(self).extra_data
    player:drawCards(1, jiange.name)
    room:useCard(use)
    use.tos = table.filter(use.tos, function (p)
      return player:canUseTo(use.card, p, { bypass_times = true })
    end)
    if player.hp > 0 and #use.tos > 0 and
      room:askToSkillInvoke(player, {
        skill_name = jiange.name,
        prompt = "#ofl__jiange-use",
      }) then
      room:loseHp(player, 1, jiange.name, player)
      room:useCard(use)
    end
  end,
})

return jiange
