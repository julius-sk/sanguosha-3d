
local hanzhan = fk.CreateSkill {
  name = "ofl_shi__hanzhan",
}

Fk:loadTranslationTable{
  ["ofl_shi__hanzhan"] = "酣战",
  [":ofl_shi__hanzhan"] = "你每回合首次造成和受到伤害后，你可以将手牌摸至体力上限，并视为使用一张【决斗】。",

  ["#ofl_shi__hanzhan-invoke"] = "酣战：你可以将手牌摸至体力上限，视为使用一张【决斗】",
  ["#ofl_shi__hanzhan-use"] = "酣战：请视为使用【决斗】",

  ["$ofl_shi__hanzhan1"] = "君壮情烈胆，某必当奉陪！",
  ["$ofl_shi__hanzhan2"] = "哼！你我再斗一番，方知孰为霸王！",
}

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player.maxHp - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, hanzhan.name)
      if player.dead then return end
    end
    room:askToUseVirtualCard(player, {
      name = "duel",
      skill_name = hanzhan.name,
      prompt = "#ofl_shi__hanzhan-use",
      cancelable = false,
    })
  end,
}

hanzhan:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(hanzhan.name) then
      local damage_events = player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.from == player
      end, Player.HistoryTurn)
      return #damage_events > 0 and damage_events[1].data == data
    end
  end,
  on_use = spec.on_use,
})

hanzhan:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(hanzhan.name) then
      local damage_events = player.room.logic:getActualDamageEvents(1, function (e)
        return e.data.to == player
      end, Player.HistoryTurn)
      return #damage_events > 0 and damage_events[1].data == data
    end
  end,
  on_use = spec.on_use,
})

return hanzhan
