
local genggeng = fk.CreateSkill {
  name = "mini__genggeng",
}

Fk:loadTranslationTable{
  ["mini__genggeng"] = "羹更",
  [":mini__genggeng"] = "准备阶段、出牌阶段或结束阶段开始时，你可以选择一项：<br>"..
  "1.手牌上限+X；<br>"..
  "2.与至多X名其他角色进行<a href='zhuluPindian'>逐鹿</a>；<br>"..
  "3.摸X张牌。<br>"..
  "（X为你本局游戏选择此项的次数且包含此次，最大为4）<br>"..
  "然后若你选择项与上次发动此技能相同，你不能在下个准备阶段和结束阶段发动此技能。",

  ["mini__genggeng_1"] = "手牌上限+%arg",
  ["mini__genggeng_2"] = "与至多%arg名其他角色进行逐鹿拼点",
  ["mini__genggeng_3"] = "摸%arg张牌",
  ["#mini__genggeng-choose"] = "羹更：与至多%arg名其他角色进行逐鹿拼点",

  ["$mini__genggeng1"] = "他年羹尧不敢的，我敢！",
  ["$mini__genggeng2"] = "嫌短？我看你们是不想更了！",
}

local U = require "packages.utility.utility"

genggeng:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(genggeng.name) then
      if player.phase == Player.Play then
        return true
      elseif table.contains({ Player.Start, Player.Finish }, player.phase) then
        return player:getMark("mini__genggeng_prohibit_"..data.phase) == 0
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = {}
    for i = 1, 3 do
      local n = 1 + #table.filter(player:getTableMark(genggeng.name), function (t)
        return t == i
      end)
      n = math.min(n, 4)
      table.insert(all_choices, "mini__genggeng_"..i..":::"..n)
    end
    local choices = table.simpleClone(all_choices)
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return player:canPindian(p)
    end)
    if #targets == 0 then
      table.remove(choices, 2)
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = genggeng.name,
      all_choices = all_choices,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      local tos = {}
      if choice:startsWith("mini__genggeng_2") then
        local n = tonumber(string.split(choice, ":")[4])
        tos = room:askToChoosePlayers(player, {
          targets = targets,
          min_num = 1,
          max_num = n,
          prompt = "#mini__genggeng-choose:::"..n,
          skill_name = genggeng.name,
          cancelable = true,
        })
        if #tos == 0 then return end
        room:sortByAction(tos)
      end
      event:setCostData(self, { tos = tos, choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = tonumber(event:getCostData(self).choice[16])
    local n = tonumber(string.split(event:getCostData(self).choice, ":")[4])
    local yes = #player:getTableMark(genggeng.name) > 0 and
      choice == player:getTableMark(genggeng.name)[#player:getTableMark(genggeng.name)]
    room:addTableMark(player, genggeng.name, choice)
    if choice == 1 then
      room:addPlayerMark(player, MarkEnum.AddMaxCards, n)
    elseif choice == 2 then
      U.startZhuLu(player, event:getCostData(self).tos, genggeng.name)
    elseif choice == 3 then
      player:drawCards(n, genggeng.name)
    end
    if yes and not player.dead then
      local phase_event = room.logic:getCurrentEvent():findParent(GameEvent.Phase, true)
      if phase_event then
        room:setPlayerMark(player, "mini__genggeng_prohibit_"..data.phase, phase_event.id)
      end
    end
  end,

  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and
      player:getMark("mini__genggeng_prohibit_"..data.phase) ~= player.room.logic:getCurrentEvent().id
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "mini__genggeng_prohibit_"..data.phase, 0)
  end,
})

return genggeng
