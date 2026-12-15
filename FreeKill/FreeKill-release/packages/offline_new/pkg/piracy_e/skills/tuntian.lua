
local tuntian = fk.CreateSkill({
  name = "ofl_shi__tuntian",
  tags = { Skill.Charge },
})

Fk:loadTranslationTable{
  ["ofl_shi__tuntian"] = "屯田",
  [":ofl_shi__tuntian"] = "蓄力技（1/3），出牌阶段限一次，你可以消耗1点蓄力点，令一名角色将一张牌置于你的武将牌上，称为“田”。" ..
  "回合结束时，你摸X张牌（X为你本回合消耗的蓄力点数）。当你于回合外失去牌或“田”后，你获得1点蓄力点。",

  ["#ofl_shi__tuntian"] = "屯田：消耗1点蓄力点，令一名角色将一张牌置为“田”",
  ["#ofl_shi__tuntian-give"] = "屯田：请将一张牌置为 %src 的“田”",
  ["$ofl_shi__dengai_field"] = "田",

  ["$ofl_shi__tuntian1"] = "屯田开渠，为军农要用。",
  ["$ofl_shi__tuntian2"] = "农者，胜之本也。",
}

local U = require "packages.utility.utility"

tuntian:addEffect("active", {
  anim_type = "control",
  prompt = "#ofl_shi__tuntian",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and player:getMark("skill_charge") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and not to_select:isNude()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    U.skillCharged(player, -1)
    local card = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = tuntian.name,
      prompt = "#ofl_shi__tuntian-give:"..player.id,
      cancelable = false,
    })
    player:addToPile("$ofl_shi__dengai_field", card, false, tuntian.name, target)
  end,
})

tuntian:addEffect(fk.TurnEnd, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tuntian.name) and
      player:usedEffectTimes(tuntian.name, Player.HistoryTurn) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(player:usedEffectTimes(tuntian.name, Player.HistoryTurn), tuntian.name)
  end,
})

tuntian:addEffect(fk.AfterCardsMove, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tuntian.name) and player.room:getCurrent() ~= player and
      player:getMark("skill_charge") < player:getMark("skill_charge_max") then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            elseif info.fromSpecialName == "$ofl_shi__dengai_field" then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    U.skillCharged(player, 1)
  end,
})

tuntian:addAcquireEffect(function (self, player)
  U.skillCharged(player, 1, 3)
end)

tuntian:addLoseEffect(function (self, player)
  U.skillCharged(player, -1, -3)
end)

return tuntian
