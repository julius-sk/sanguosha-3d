
local feibian = fk.CreateSkill {
  name = "ofl2__feibian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl2__feibian"] = "飞辩",
  [":ofl2__feibian"] = "锁定技，你于回合内使用一张牌后，或其他角色对你使用一张牌后，你弃置使用者的一张手牌。"..
  "每个回合结束时，你令本回合使用牌数唯一最多或唯一最少的角色失去1点体力。",

  ["#ofl2__feibian-discard"] = "飞辩：弃置 %dest 一张手牌",
  ["#ofl2__feibian-choose"] = "飞辩：令其中一名角色失去1点体力",

  ["$ofl2__feibian1"] = "翦我翅翎，陷我雕笼，不绝我昆仑之想！",
  ["$ofl2__feibian2"] = "锦衣绣裳，天地生养。毁誉？哼，于我如犬吠。",
}

feibian:addEffect(fk.CardUseFinished, {
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(feibian.name) and not target:isKongcheng() then
      if target == player then
        return player.room:getCurrent() == player
      else
        return table.contains(data.tos, player)
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = { target } })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    if target == player then
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = feibian.name,
        prompt = "#ofl2__feibian-discard::"..player.id,
        cancelable = false,
      })
    else
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "h",
        skill_name = feibian.name,
        prompt = "#ofl2__feibian-discard::"..target.id,
      })
      room:throwCard(id, feibian.name, target, player)
    end
  end,
})

feibian:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(feibian.name) then
      local dat = {}
      for _, p in ipairs(player.room:getAlivePlayers(false)) do
        dat[p] = 0
      end
      player.room.logic:getEventsOfScope(GameEvent.UseCard, 1, function (e)
        if e.data.from and not e.data.from.dead then
          dat[e.data.from] = dat[e.data.from] + 1
        end
      end, Player.HistoryTurn)
      local minKey, maxKey, minVal, maxVal
      local minCount, maxCount = 0, 0
      for k, v in pairs(dat) do
        if minVal == nil or v < minVal then
          minVal, minKey, minCount = v, k, 1
        elseif v == minVal then
          minCount = minCount + 1
        end
        if maxVal == nil or v > maxVal then
          maxVal, maxKey, maxCount = v, k, 1
        elseif v == maxVal then
          maxCount = maxCount + 1
        end
      end
      if minCount ~= 1 then minKey = nil end
      if maxCount ~= 1 then maxKey = nil end
      local targets = {}
      if minKey and not minKey.dead then
        table.insert(targets, minKey)
      end
      if maxKey and not maxKey.dead then
        table.insert(targets, maxKey)
      end
      if #targets > 0 then
        event:setCostData(self, { extra_data = targets })
        return true
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = event:getCostData(self).extra_data,
      skill_name = feibian.name,
      prompt = "#ofl2__feibian-choose",
      cancelable = false,
    })[1]
    room:loseHp(to, 1, feibian.name)
  end,
})

return feibian
