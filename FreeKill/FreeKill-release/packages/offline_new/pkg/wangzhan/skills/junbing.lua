
local junbing = fk.CreateSkill {
  name = "wzzz__junbing",
  dynamic_desc = function (self, player, lang)
    if Fk:currentRoom():isGameMode("1v2_mode") or Fk:currentRoom():isGameMode("2v2_mode") or Fk:currentRoom():isGameMode("3v3_mode") then
      return "wzzz__junbing_1v2"
    else
      return "wzzz__junbing_role"
    end
  end,
}

Fk:loadTranslationTable{
  ["wzzz__junbing"] = "郡兵",
  [":wzzz__junbing"] = "一名角色的结束阶段，若其手牌数小于体力值，其可以摸一张牌并交给你所有手牌，然后你可以交给其等量的牌。<br>"..
  "若为团队模式，修改为：“若其手牌数小于2”。",

  [":wzzz__junbing_1v2"] = "一名角色的结束阶段，若其手牌数小于2，其可以摸一张牌并交给你所有手牌，然后你可以交给其等量的牌。",
  [":wzzz__junbing_role"] = "一名角色的结束阶段，若其手牌数小于体力值，其可以摸一张牌并交给你所有手牌，然后你可以交给其等量的牌。",

  ["#wzzz__junbing-self"] = "郡兵：你可以摸一张牌",
  ["#wzzz__junbing-invoke"] = "郡兵：你可以发动 %src 的“郡兵”，摸一张牌，然后与其交换手牌",
  ["#wzzz__junbing-give"] = "郡兵：你可以将%arg张牌交给 %dest",

  ["$wzzz__junbing1"] = "枕戈待旦，方可立于乱世。",
  ["$wzzz__junbing2"] = "郡兵守城，可解危困。",
}

junbing:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(junbing.name) and target.phase == Player.Finish and not target.dead then
      if player.room:isGameMode("1v2_mode") or player.room:isGameMode("2v2_mode") or player.room:isGameMode("3v3_mode") then
        return target:getHandcardNum() < 2
      else
        return target:getHandcardNum() < target.hp
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(target, {
      skill_name = junbing.name,
      prompt = target == player and "#wzzz__junbing-self" or "#wzzz__junbing-invoke:"..player.id,
    }) then
      event:setCostData(self, {tos = { target }})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    target:drawCards(1, junbing.name)
    if target == player or target.dead or player.dead or target:isKongcheng() then return false end
    local cards = table.simpleClone(target:getCardIds("h"))
    room:moveCardTo(cards, Player.Hand, player, fk.ReasonGive, junbing.name, nil, false, target)
    if target.dead or player.dead or player:isNude() then return end
    local n = math.min(#cards, #player:getCardIds("he"))
    cards = room:askToCards(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = junbing.name,
      cancelable = true,
      prompt = "#wzzz__junbing-give::"..target.id..":"..n,
    })
    if #cards > 0 then
      room:moveCardTo(cards, Player.Hand, target, fk.ReasonGive, junbing.name, nil, false, player)
    end
  end,
})

return junbing
