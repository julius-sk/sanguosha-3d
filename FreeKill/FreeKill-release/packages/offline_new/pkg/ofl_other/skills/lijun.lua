
local lijun = fk.CreateSkill {
  name = "ofl_ex__lijun",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["ofl_ex__lijun"] = "立军",
  [":ofl_ex__lijun"] = "主公技，其他吴势力角色的出牌阶段内限一次，其使用牌结算完毕后，你可以获得此牌并令其视为使用一张无距离次数限制的任意【杀】。",

  ["#ofl_ex__lijun-invoke"] = "立军：你可以获得 %dest 使用的%arg，其视为使用一张无距离次数限制的任意【杀】",
  ["#ofl_ex__lijun-use"] = "立军：视为使用一张无距离次数限制的任意【杀】",
}

lijun:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(lijun.name) and
      target.kingdom == "wu" and target.phase == Player.Play and
      player.room:getCardArea(data.card) == Card.Processing and
      player:usedSkillTimes(lijun.name, Player.HistoryPhase) == 0
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = lijun.name,
      prompt = "#ofl_ex__lijun-invoke::"..target.id..":"..data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(data.card, Card.PlayerHand, player, fk.ReasonPrey, lijun.name, nil, true, player)
    if not target.dead then
      local names = table.filter(Fk:getAllCardNames("b"), function (name)
        return Fk:cloneCard(name).trueName == "slash"
      end)
      room:askToUseVirtualCard(target, {
        name = names,
        skill_name = lijun.name,
        prompt = "#ofl_ex__lijun-use",
        cancelable = false,
        extra_data = {
          bypass_distances = true,
          bypass_times = true,
          extraUse = true,
        },
      })
    end
  end,
})

return lijun
