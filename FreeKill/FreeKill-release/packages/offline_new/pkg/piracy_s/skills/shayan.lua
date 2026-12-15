
local shayan = fk.CreateSkill {
  name = "ofl_evil__shayan",
}

Fk:loadTranslationTable{
  ["ofl_evil__shayan"] = "煞焰",
  [":ofl_evil__shayan"] = "当你使用普通【杀】时，你可以将此【杀】改为火【杀】，你使用火【杀】可以多选择一个目标。",

  ["#ofl_evil__shayan-invoke"] = "煞焰：是否将%arg改为火【杀】？",
  ["#ofl_evil__shayan-choose"] = "煞焰：你可以为此%arg增加一个目标",
}

shayan:addEffect(fk.AfterCardUseDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shayan.name) and data.card.name == "slash"
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shayan.name,
      prompt = "#ofl_evil__shayan-invoke:::"..data.card:toLogString()
    })
  end,
  on_use = function(self, event, target, player, data)
    data:changeCard("archery_attack", data.card.suit, data.card.number, shayan.name)
  end,
})

shayan:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shayan.name) and
      data.card.name == "fire__slash" and #data:getExtraTargets() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = data:getExtraTargets(),
      min_num = 1,
      max_num = 1,
      prompt = "#ofl_evil__shayan-choose:::"..data.card:toLogString(),
      skill_name = shayan.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    data:addTarget(event:getCostData(self).tos[1])
  end,
})

return shayan
