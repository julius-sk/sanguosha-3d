
local qiangji = fk.CreateSkill {
  name = "mini__qiangji",
}

Fk:loadTranslationTable{
  ["mini__qiangji"] = "强忌",
  [":mini__qiangji"] = "每回合限两次，当一名其他角色于其回合外获得手牌后，你可以猜测其手牌中牌最多的一种花色，若你猜对，对其造成1点伤害。",

  ["#mini__qiangji-choice"] = "强忌：猜测 %dest 手牌中最多的花色，若猜对，对其造成1点伤害",

  ["$mini__qiangji1"] = "兰芷变而不芳，荃蕙化而为茅。",
  ["$mini__qiangji2"] = "中冓之言，不可道也。",
}

qiangji:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  trigger_times = function(self, event, target, player, data)
    local targets = event:getSkillData(self, "mini__qiangji_" .. player.id)
    if targets then
      local unDoneTargets = table.simpleClone(targets.unDone)
      for _, to in ipairs(unDoneTargets) do
        if not to:isAlive() or to:isNude() then
          table.remove(targets.unDone, 1)
        else
          break
        end
      end
      return #targets.unDone + #targets.done
    end

    local moveMap = {}
    for _, move in ipairs(data) do
      if
        move.to and
        move.to ~= player and
        player.room:getCurrent() ~= move.to and
        move.toArea == Card.PlayerHand
      then
        table.insert(moveMap, move.to)
      end
    end

    targets = { unDone = {}, done = {} }
    table.insertTableIfNeed(targets.unDone, moveMap)

    if #targets.unDone > 0 then
      player.room:sortByAction(targets.unDone)
      event:setSkillData(self, "mini__qiangji_" .. player.id, targets)
    end
    return #targets.unDone
  end,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(qiangji.name) and player:usedSkillTimes(qiangji.name, Player.HistoryTurn) < 2
  end,
  on_cost = function(self, event, target, player, data)
    local targets = event:getSkillData(self, "mini__qiangji_" .. player.id)
    local to = table.remove(targets.unDone, 1)
    table.insert(targets.done, to)
    event:setSkillData(self, "mini__qiangji_" .. player.id, targets)
    local choice = player.room:askToChoice(player, {
      choices = { "log_spade", "log_club", "log_heart", "log_diamond" },
      skill_name = qiangji.name,
      prompt = "#mini__qiangji-choice::" .. to.id,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { tos = { to }, choice = choice })
      return true
    end
  end,
  on_trigger = function(self, event, target, player, data)
    event:setSkillData(self, "cancel_cost", false)
    self:doCost(event, target, player, data)
    event:setSkillData(self, "cancel_cost", false)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    room:sendLog{
      type = "#Choice",
      from = player.id,
      arg = event:getCostData(self).choice,
      toast = true,
    }
    local nums = {
      ["log_spade"] = 0,
      ["log_club"] = 0,
      ["log_heart"] = 0,
      ["log_diamond"] = 0,
    }
    for _, id in ipairs(to:getCardIds("h")) do
      nums[Fk:getCardById(id):getSuitString(true)] = nums[Fk:getCardById(id):getSuitString(true)] + 1
    end
    local n = nums[choice]
    for _, num in pairs(nums) do
      if num > n then
        return
      end
    end
    room:damage{
      from = player,
      to = to,
      damage = 1,
      skillName = qiangji.name,
    }
  end,
})

return qiangji
