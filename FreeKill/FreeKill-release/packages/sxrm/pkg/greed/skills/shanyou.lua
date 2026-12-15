local shanyou = fk.CreateSkill {
  name = "shanyou",
}

Fk:loadTranslationTable{
  ["shanyou"] = "善诱",
  [":shanyou"] = "结束阶段，你可以选择一项并移除，然后将之作为选项加入本局整肃奖励：1.造成1点伤害；2.获得一名角色一张手牌；3.弃置场上两张牌。",

  ["#shanyou-choice"] = "善诱：你可以选择一项并移除，然后将之作为选项加入本局整肃奖励",
  ["shanyou_damage"] = "造成1点伤害",
  ["shanyou_prey"] = "获得一名角色一张手牌",
  ["shanyou_throw"] = "弃置场上两张牌",
  ["#shanyou-damage"] = "善诱：造成1点伤害",
  ["#shanyou-prey"] = "善诱：获得一名角色一张手牌",
  ["#shanyou-throw"] = "善诱：弃置场上两张牌",
}

local U = require "packages.utility.utility"

local function shanyouDamage (player)
  local room = player.room
  local tos = room:askToChoosePlayers(player, {
    min_num = 1, max_num = 1, targets = room.alive_players, skill_name = shanyou.name,
    prompt = "#shanyou-damage", cancelable = false,
  })
  local to = tos[1]
  if not to then return end
  room:damage { from = player, to = to, damage = 1, skillName = shanyou.name }
end

local function shanyouPrey (player)
  local room = player.room
  local targets = table.filter(room:getOtherPlayers(player, false), function (p) return not p:isKongcheng() end)
  if #targets == 0 then return false end
  local tos = room:askToChoosePlayers(player, {
    min_num = 1, max_num = 1, targets = targets, skill_name = shanyou.name,
    prompt = "#shanyou-prey", cancelable = false,
  })
  local to = tos[1]
  if not to then return end
  local cid = room:askToChooseCard(player, {
    target = to, skill_name = shanyou.name, flag = "h",
  })
  room:obtainCard(player, cid, false, fk.ReasonPrey, player, shanyou.name)
end

local function shanyouThrow (player)
  local room = player.room
  for _ = 1, 2 do
    if player.dead then break end
    local targets = table.filter(room.alive_players, function (p) return #p:getCardIds("ej") > 0 end)
    if #targets == 0 then return false end
    local tos = room:askToChoosePlayers(player, {
      min_num = 1, max_num = 1, targets = targets, skill_name = shanyou.name,
      prompt = "#shanyou-throw", cancelable = false,
    })
    local to = tos[1]
    if not to then return end
    local cid = room:askToChooseCard(player, {
      target = to, skill_name = shanyou.name, flag = "ej",
    })
    room:throwCard(cid, shanyou.name, to, player)
  end
end

shanyou:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(shanyou.name) and target == player
      and data.phase == Player.Finish
      and #player:getTableMark("shanyou_removed") < 3
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = {"shanyou_damage", "shanyou_prey", "shanyou_throw"}
    local removed = player:getTableMark("shanyou_removed")
    local choices = table.filter(all_choices, function(x) return not table.contains(removed, x) end)
    table.insert(choices, "Cancel")
    table.insert(all_choices, "Cancel")
    local choice = room:askToChoice(player, {
      skill_name = shanyou.name, choices = choices, all_choices = all_choices, cancelable = true,
      prompt = "#shanyou-choice",
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    room:addTableMark(player, "shanyou_removed", choice)
    if choice == "shanyou_damage" then
      shanyouDamage(player)
    elseif choice == "shanyou_prey" then
      shanyouPrey(player)
    elseif choice == "shanyou_throw" then
      shanyouThrow(player)
    end
    U.addZhengsuReward(room, choice)
  end,
})

U.registerZhengsuReward("shanyou_damage", shanyouDamage)
U.registerZhengsuReward("shanyou_prey", shanyouPrey)
U.registerZhengsuReward("shanyou_throw", shanyouThrow)

return shanyou
