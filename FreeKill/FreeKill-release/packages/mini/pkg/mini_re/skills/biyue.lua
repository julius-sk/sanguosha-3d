
local biyue = fk.CreateSkill({
  name = "mini_mou__biyue",
})

Fk:loadTranslationTable{
  ["mini_mou__biyue"] = "闭月",
  [":mini_mou__biyue"] = "结束阶段，你可以摸X+1张牌并令一名其他角色弃置X张牌（X为本回合受到过伤害的角色数，至少为1，至多为4）。",

  ["#mini_mou__biyue-draw"] = "闭月：你可以摸%arg张牌",
  ["#mini_mou__biyue-choose"] = "闭月：你可以令一名其他角色弃%arg张牌",

  ["$mini_mou__biyue1"] = "娇容胜月，柔情似水。",
  ["$mini_mou__biyue2"] = "惊鸿之姿，闭月之貌。",
}

biyue:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(biyue.name) and player.phase == Player.Finish
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = {}
    room.logic:getActualDamageEvents(1, function(e)
      if table.insertIfNeed(targets, e.data.to.id) then
        return #targets == 4
      end
    end, Player.HistoryTurn)
    local n = math.max(#targets, 1)
    if room:askToSkillInvoke(player, {
      skill_name = biyue.name,
      prompt = "#mini_mou__biyue-draw:::"..(n + 1),
    }) then
      event:setCostData(self, { n = n })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).n
    player:drawCards(n + 1, biyue.name)
    if player.dead then return end
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isNude()
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = biyue.name,
      prompt = "#mini_mou__biyue-choose:::"..n,
      cancelable = true,
    })
    if #to > 0 then
      room:askToDiscard(to[1], {
        min_num = n,
        max_num = n,
        include_equip = true,
        skill_name = biyue.name,
        cancelable = false,
      })
    end
  end,
})

local AI = Fk.Ltk.AI
biyue:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return biyue
