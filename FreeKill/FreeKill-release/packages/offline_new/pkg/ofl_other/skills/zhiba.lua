local zhiba = fk.CreateSkill {
  name = "ofl_ex__zhiba",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable {
  ["ofl_ex__zhiba"] = "制霸",
  [":ofl_ex__zhiba"] = "主公技，吴势力角色的准备阶段，你可以令其与一名角色拼点，若其赢，其视为使用一张【决斗】。",

  ["#ofl_ex__zhiba-choose"] = "制霸：令 %dest 与你指定的角色拼点，若其赢，其视为使用一张【决斗】",
  ["#ofl_ex__zhiba-duel"] = "制霸：请视为使用一张【决斗】",
}

zhiba:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target.kingdom == "wu" and player:hasSkill(zhiba.name) and target.phase == Player.Start and
        not target:isKongcheng() and
        table.find(player.room:getOtherPlayers(target, false), function(p)
          return target:canPindian(p)
        end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(target, false), function(p)
      return target:canPindian(p)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#ofl_ex__zhiba-choose::" .. target.id,
      skill_name = zhiba.name,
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
    local pindian = target:pindian({ to }, zhiba.name)
    if pindian.results[to].winner == target and not target.dead then
      room:askToUseVirtualCard(target, {
        name = "duel",
        skill_name = zhiba.name,
        prompt = "#ofl_ex__zhiba-duel",
        cancelable = false,
      })
    end
  end,
})

return zhiba
