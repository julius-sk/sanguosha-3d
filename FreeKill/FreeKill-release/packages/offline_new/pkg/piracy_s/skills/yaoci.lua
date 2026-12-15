
local yaoci = fk.CreateSkill {
  name = "ofl_evil__yaoci",
}

Fk:loadTranslationTable{
  ["ofl_evil__yaoci"] = "妖辞",
  [":ofl_evil__yaoci"] = "出牌阶段开始时，你可以与一名角色拼点，若你赢，本回合你使用基本牌或普通锦囊牌可以增加或减少一个目标。",

  ["#ofl_evil__yaoci-invoke"] = "妖辞：你可以拼点，若赢，本回合基本牌或锦囊牌可以增加/减少一个目标",
  ["@@ofl_evil__yaoci-turn"] = "妖辞",
  ["#ofl_evil__yaoci-choose"] = "妖辞：你可以为%arg增加或减少一个目标",
}

yaoci:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(yaoci.name) and player.phase == Player.Play and
      table.find(player.room:getOtherPlayers(player, false), function(p)
        return player:canPindian(p)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function(p)
      return player:canPindian(p)
    end)
    local to = room:askToChoosePlayers(player, {
      skill_name = yaoci.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#ofl_evil__yaoci-invoke",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local pindian = player:pindian({to}, yaoci.name)
    if player.dead then return end
    if pindian.results[to].winner == player then
      room:setPlayerMark(player, "@@ofl_evil__yaoci-turn", 1)
    end
  end,
})

yaoci:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@ofl_evil__yaoci-turn") > 0 and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick())
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = data:getExtraTargets({ bypass_distances = true })
    if #data.tos > 1 then
      table.insertTable(targets, data.tos)
    end
    if #targets == 0 then return false end
    local to = room:askToChoosePlayers(player, {
      skill_name = yaoci.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#ofl_evil__yaoci-choose:::"..data.card:toLogString(),
      cancelable = true,
      extra_data = table.map(data.tos, Util.IdMapper),
      target_tip_name = "addandcanceltarget_tip",
    })
    if #to > 0 then
      to = to[1]
      if table.contains(data.tos, to) then
        data:removeTarget(to)
      else
        data:addTarget(to)
      end
    end
  end,
})

return yaoci
