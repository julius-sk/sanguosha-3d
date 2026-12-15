
local yuanmo = fk.CreateSkill {
  name = "ofl_shi__yuanmo",
}

Fk:loadTranslationTable{
  ["ofl_shi__yuanmo"] = "远谟",
  [":ofl_shi__yuanmo"] = "每回合限一次，准备阶段，或当你受到伤害后，你可以移动场上的一张牌，然后你可以令你和因此失去牌的角色各摸一张牌。",

  ["#ofl_shi__yuanmo-move"] = "远谟：你可以移动场上一张牌，然后可以与失去牌的角色各摸一张牌",
  ["#ofl_shi__yuanmo-draw"] = "远谟：是否与 %dest 各摸一张牌？",

  ["$ofl_shi__yuanmo1"] = "欲得大业，需以远谋。",
  ["$ofl_shi__yuanmo2"] = "主公但行吾计，势必功成。",
  ["$ofl_shi__yuanmo3"] = "远谋者思患而豫防，以备后事之变。",
}

local spec = {
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = room:askToChooseToMoveCardInBoard(player, {
      skill_name = yuanmo.name,
      prompt = "#ofl_shi__yuanmo-move",
      cancelable = true,
    })
    if #targets > 0 then
      event:setCostData(self, { tos = targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = event:getCostData(self).tos
    local result = room:askToMoveCardInBoard(player, {
      skill_name = yuanmo.name,
      target_one = targets[1],
      target_two = targets[2],
    })
    if player.dead or result == nil or result.from.dead then return end
    if room:askToSkillInvoke(player, {
        skill_name = yuanmo.name,
        prompt = "#ofl_shi__yuanmo-draw::"..result.from.id,
      }) then
      player:drawCards(1, yuanmo.name)
      if not result.from.dead then
        result.from:drawCards(1, yuanmo.name)
      end
    end
  end,
}

yuanmo:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuanmo.name) and player.phase == Player.Start and
      #player.room:canMoveCardInBoard() > 0 and player:usedSkillTimes(yuanmo.name, Player.HistoryTurn) == 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

yuanmo:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yuanmo.name) and
      #player.room:canMoveCardInBoard() > 0 and player:usedSkillTimes(yuanmo.name, Player.HistoryTurn) == 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

return yuanmo
