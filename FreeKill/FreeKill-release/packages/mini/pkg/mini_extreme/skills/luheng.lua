
local luheng = fk.CreateSkill {
  name = "mini__luheng",
}

Fk:loadTranslationTable{
  ["mini__luheng"] = "戮衡",
  [":mini__luheng"] = "结束阶段，若你本回合发动过〖纵阋〗，你可以选择一名本回合参与过“逐鹿”中手牌数最多的其他角色，视为对其使用一张【杀】。",

  ["#mini__luheng-choose"] = "戮衡：视为对一名角色使用【杀】",

  ["$mini__luheng1"] = "放肆！汝可知欺君之罪？",
  ["$mini__luheng2"] = "卿欲试朕之龙威乎？"
}

luheng:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(luheng.name) and player.phase == Player.Finish and
      player:usedSkillTimes("mini__zongxi", Player.HistoryTurn) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = {}
    room.logic:getEventsOfScope(GameEvent.JointPindian, 1, function(e)
      local pindian = e.data
      if pindian.subType == "zhulu" then
        table.insertIfNeed(targets, pindian.from)
        table.insertTableIfNeed(targets, pindian.tos)
      end
    end, Player.HistoryTurn)
    targets = table.filter(targets, function(p)
      return p:isAlive() and p ~= player
    end)
    if #targets == 0 then return end
    local maxNum = 0
    for _, p in ipairs(targets) do
      maxNum = math.max(maxNum, p:getHandcardNum())
    end
    targets = table.filter(targets, function(p)
      return p:getHandcardNum() == maxNum and not player:isProhibited(p, Fk:cloneCard("slash"))
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      prompt = "#mini__luheng-choose",
      skill_name = luheng.name,
      targets = targets,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    player.room:useVirtualCard("slash", nil, player, event:getCostData(self).tos[1], luheng.name, true)
  end,
})

return luheng
