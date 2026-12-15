
local kanpo = fk.CreateSkill({
  name = "mini_mou__kanpo",
})

Fk:loadTranslationTable{
  ["mini_mou__kanpo"] = "看破",
  [":mini_mou__kanpo"] = "每轮开始时，你清除〖看破〗记录的牌名，然后你可以记录至多2个非装备牌牌名"..
  "（可重复选择；不可选择上次记录过的牌名；每局游戏至多记录4个牌名）。"..
  "其他角色使用与你记录牌名相同的牌时，你可以移除一个对应牌名记录，令此牌无效且你摸两张牌。",

  ["#mini_mou__kanpo-choice"] = "看破：选择至多2个牌名，其他角色使用同名牌时，你可以令其无效并摸两张牌",
  ["#mini_mou__kanpo-invoke"] = "看破：是否令 %dest 使用的%arg无效，你摸两张牌？",
  ["@[private]$mini_mou__kanpo"] = "看破",

  ["$mini_mou__kanpo1"] = "敌已计穷势迫，现欲拼死一搏矣。",
  ["$mini_mou__kanpo2"] = "可笑汝错漏百出，却仍不自知。",
}

local U = require "packages.utility.utility"

kanpo:addEffect(fk.RoundStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(kanpo.name) then
      if player:getMark("@[private]$mini_mou__kanpo") ~= 0 then return true end
      return player:getMark("mini_mou__kanpo_times") < 4
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local all_names = player:getMark("mini_mou__kanpo")
    if all_names == 0 then
      all_names = Fk:getAllCardNames("btd", true)
      room:setPlayerMark(player, "mini_mou__kanpo", all_names)
    end
    local names = table.simpleClone(all_names)

    if player:getMark("@[private]$mini_mou__kanpo") ~= 0 then
      room:setPlayerMark(player, "@[private]$mini_mou__kanpo", 0)
    end

    for _, name in ipairs(player:getTableMark("mini_mou__kanpo_last_chosen")) do
      table.removeOne(names, name)
    end

    local max_limit = 4 - player:getMark("mini_mou__kanpo_times")
    if max_limit > 0 then
      local mark = U.askForChooseCardNames(room, player, names, 1, 2, kanpo.name, "#mini_mou__kanpo-choice",
      all_names, true, true)
      if #mark > 0 then
        room:addPlayerMark(player, "mini_mou__kanpo_times", #mark)
        U.setPrivateMark(player, "$mini_mou__kanpo", mark)
        room:setPlayerMark(player, "mini_mou__kanpo_last_chosen", table.simpleClone(mark))
      else
        room:setPlayerMark(player, "mini_mou__kanpo_last_chosen", 0)
      end
    end
  end,
})

kanpo:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(kanpo.name) and
      target ~= player and
      table.contains(U.getPrivateMark(player, "$mini_mou__kanpo"), data.card.trueName)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if
      room:askToSkillInvoke(
        player,
        {
          skill_name = kanpo.name,
          prompt = "#mini_mou__kanpo-invoke::" .. target.id .. ":" .. data.card:toLogString()
        }
      )
    then
      event:setCostData(self, { tos = {target} })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local mark = U.getPrivateMark(player, "$mini_mou__kanpo")
    table.removeOne(mark, data.card.trueName)
    if #mark > 0 then
      U.setPrivateMark(player, "$mini_mou__kanpo", mark)
    else
      room:setPlayerMark(player, "@[private]$mini_mou__kanpo", 0)
    end
    data:setNullified()
    player:drawCards(2, kanpo.name)
  end,
})

kanpo:addLoseEffect(function (self, player)
  player.room:setPlayerMark(player, "@[private]$mini_mou__kanpo", 0)
  player.room:setPlayerMark(player, "mini_mou__kanpo_last_chosen", 0)
  player.room:setPlayerMark(player, "mini_mou__kanpo_times", 0)
end)

return kanpo
