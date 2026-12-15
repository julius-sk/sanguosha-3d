local jiaofeng = fk.CreateSkill {
  name = "mini__jiaofengt",
}

Fk:loadTranslationTable{
  ["mini__jiaofengt"] = "绞锋",
  [":mini__jiaofengt"] = "出牌阶段开始时，你可以选择一名其他角色并选择至多两项：1.你从牌堆随机获得一张【杀】并与其各视为使用一张【酒】；" ..
  "2.本回合其成为你使用【杀】和【决斗】的额外目标。若你选择了所有项，其可使用一张【杀】（无距离限制）。",

  ["#mini__jiaofengt-choose"] = "绞锋：你可选择一名其他角色，随后选择至多两项执行",
  ["mini__jiaofengt_slash"] = "获得一张【杀】并与其各视为使用一张【酒】",
  ["mini__jiaofengt_target"] = "本回合其成为你【杀】和【决斗】的额外目标",
  ["#mini__jiaofengt-choice"] = "绞锋：你可选择至多两项，若两项均选择，最后 %dest 可使用一张【杀】（无距离限制）",
  ["@@mini__jiaofengt_target-turn-noclear"] = "绞锋",
  ["#mini__jiaofengt-slash"] = "绞锋：你可使用一张【杀】（无距离限制）",

  ["$mini__jiaofengt1"] = "吾断一膊，汝失一手，问君孰胜孰败？",
  ["$mini__jiaofengt2"] = "且看神亭战后，孙策可还有锋芒？",
}

jiaofeng:addEffect(fk.EventPhaseStart, {
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player.phase == Player.Play and
      player:hasSkill(jiaofeng.name) and
      table.find(player.room.alive_players, function(p) return p ~= player end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = jiaofeng.name,
        prompt = "#mini__jiaofengt-choose",
      }
    )

    if #tos < 1 then
      return false
    end

    local choices = room:askToChoices(
      player,
      {
        min_num = 1,
        max_num = 2,
        choices = { "mini__jiaofengt_slash", "mini__jiaofengt_target" },
        skill_name = jiaofeng.name,
        cancelable = true,
        prompt = "#mini__jiaofengt-choice::" .. tos[1].id,
      }
    )

    if #choices > 0 then
      event:setCostData(self, { tos = tos, choices = choices })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = jiaofeng.name
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choices = event:getCostData(self).choices

    if table.contains(choices, "mini__jiaofengt_slash") then
      local slash = room:getCardsFromPileByRule("slash")
      if #slash > 0 then
        room:obtainCard(player, slash, true, fk.ReasonPrey, player, skillName)
      end

      for _, p in ipairs({ player, to }) do
        if p:isAlive() then
          room:useVirtualCard("analeptic", nil, p, p, skillName, false)
        end
      end
    end

    if table.contains(choices, "mini__jiaofengt_target") and to:isAlive() then
      room:addTableMarkIfNeed(to, "@@mini__jiaofengt_target-turn-noclear", player.id)
    end

    if #choices > 1 and to:isAlive() then
      local use = room:askToUseCard(
        to,
        {
          pattern = "slash",
          skill_name = skillName,
          prompt = "#mini__jiaofengt-slash",
          extra_data = {
            bypass_distances = true,
          }
        }
      )

      if use then
        room:useCard(use)
      end
    end
  end,
})

jiaofeng:addEffect(fk.AfterCardTargetDeclared, {
  is_delay_effect = true,
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if not (target == player and table.contains({ "slash", "duel" }, data.card.trueName)) then
      return false
    end

    local targets = {}
    table.forEach(data:getExtraTargets({ bypass_distances = true, bypass_times = true }), function(p)
      if table.contains(p:getTableMark("@@mini__jiaofengt_target-turn-noclear"), player.id) then
        table.insert(targets, p)
      end
    end)

    if #targets > 0 then
      event:setCostData(self, { tos = targets })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type ServerPlayer[]
    local tos = event:getCostData(self).tos
    table.forEach(tos, function(p)
      data:addTarget(p)
    end)

    player.room:sendLog{
      type = "#AddTargetsBySkill",
      from = player.id,
      to = table.map(tos, Util.IdMapper),
      arg = jiaofeng.name,
      arg2 = data.card:toLogString(),
    }
  end,
})

return jiaofeng
