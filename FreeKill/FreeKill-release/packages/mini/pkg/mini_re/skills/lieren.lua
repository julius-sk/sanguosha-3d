
local lieren = fk.CreateSkill({
  name = "mini_mou__lieren",
})

Fk:loadTranslationTable{
  ["mini_mou__lieren"] = "烈刃",
  [":mini_mou__lieren"] = "当你使用【杀】指定一名其他角色为唯一目标后，你可以摸一张牌，然后与其拼点，"..
  "若你赢，此【杀】结算结束后，你可以对另一名其他角色造成1点伤害。",

  ["#mini_mou__lieren-invoke"] = "烈刃：你可以摸一张牌，与 %dest 拼点",
  ["#mini_mou__lieren-choose"] = "烈刃：你可以对另一名其他角色造成1点伤害",

  ["$mini_mou__lieren1"] = "刃既出，与君同破敌阵。",
  ["$mini_mou__lieren2"] = "这一刀，属于我们！",
}

lieren:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lieren.name) and
      data.card.trueName == "slash" and data.to ~= player and
      data:isOnlyTarget(data.to)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = lieren.name,
      prompt = "#mini_mou__lieren-invoke::" .. data.to.id,
    })
  end,
  on_use = function(self, event, _, player, data)
    local room = player.room
    player:drawCards(1, lieren.name)
    if not (player:isAlive() and data.to:isAlive() and player:canPindian(data.to)) then return end
    local pindian = player:pindian({ data.to }, lieren.name)
    if pindian.results[data.to].winner == player then
      data.extra_data = data.extra_data or {}
      local mini_mou__lieren_record = data.extra_data.mini_mou__lieren_record or {}
      table.insert(mini_mou__lieren_record, player.id)
      data.extra_data.mini_mou__lieren_record = mini_mou__lieren_record
    end
  end,
})

lieren:addEffect(fk.CardUseFinished, {
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and
      data.extra_data and data.extra_data.mini_mou__lieren_record and
      table.contains(data.extra_data.mini_mou__lieren_record, player.id)
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = lieren.name
    local room = player.room
    local tos = data.tos
    local targets = table.filter(room.alive_players, function(p)
      return p ~= player and not table.contains(tos, p)
    end)
    targets = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#mini_mou__lieren-choose",
      skill_name = skillName,
      cancelable = true,
    })
    if #targets > 0 then
      room:damage{
        from = player,
        to = targets[1],
        damage = 1,
        skillName = skillName,
      }
    end
  end,
})

return lieren
