-- General: 曹髦 (tj062__caomao)
-- Skill: 潜龙 (tj062__qianlong)
-- adapted from mobile/pkg/mobile_lxxh/skills/qianlong.lua (GPL-3.0)
local qianlong = fk.CreateSkill {
  name = "tj062__qianlong",
  tags = { Skill.Permanent },
  related_skills = { "tj062__qingzheng", "tj062__jiushi", "tj062__fangzhu", "tj062__juejin" },
}

Fk:loadTranslationTable{
  ["tj062__qianlong"] = "潜龙",
  [":tj062__qianlong"] = "持恒技，游戏开始时，你获得20点道心值（上限为99）。你于以下时机对应获得一定数量的道心值：当你受到1点伤害后，10点；当你造成1点伤害后，15点；当你获得牌时，5点。你根据道心值视为拥有以下技能：25点及以上，“清正”；50点及以上，“酒诗”；75点及以上，“放逐”；99点，“决进”。",

  ["@tj062__qianlong_daoxin"] = "道心值",
}

qianlong:addAcquireEffect(function (self, player, is_start)
  local room = player.room
  if player:getMark("@tj062__qianlong_daoxin") >= 25 and not player:hasSkill("tj062__qingzheng") then
    room:handleAddLoseSkills(player, "tj062__qingzheng")
  end
  if player:getMark("@tj062__qianlong_daoxin") >= 50 and not player:hasSkill("tj062__jiushi") then
    room:handleAddLoseSkills(player, "tj062__jiushi")
  end
  if player:getMark("@tj062__qianlong_daoxin") >= 75 and not player:hasSkill("tj062__fangzhu") then
    room:handleAddLoseSkills(player, "tj062__fangzhu")
  end
  if player:getMark("@tj062__qianlong_daoxin") >= 99 and not player:hasSkill("tj062__juejin") then
    room:handleAddLoseSkills(player, "tj062__juejin")
  end
end)

qianlong:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:setPlayerMark(player, "@tj062__qianlong_daoxin", 0)
  room:handleAddLoseSkills(player, "-tj062__qingzheng|-tj062__jiushi|-tj062__fangzhu|-tj062__juejin")
end)

local function ChangeDaoxin(player, num)
  local room = player.room
  local daoxin = player:getMark("@tj062__qianlong_daoxin")
  num = math.min(99 - daoxin, num)
  if num > 0 then
    room:setPlayerMark(player, "@tj062__qianlong_daoxin", daoxin + num)
    if player:getMark("@tj062__qianlong_daoxin") >= 25 and not player:hasSkill("tj062__qingzheng") then
      room:handleAddLoseSkills(player, "tj062__qingzheng")
    end
    if player:getMark("@tj062__qianlong_daoxin") >= 50 and not player:hasSkill("tj062__jiushi") then
      room:handleAddLoseSkills(player, "tj062__jiushi")
    end
    if player:getMark("@tj062__qianlong_daoxin") >= 75 and not player:hasSkill("tj062__fangzhu") then
      room:handleAddLoseSkills(player, "tj062__fangzhu")
    end
    if player:getMark("@tj062__qianlong_daoxin") >= 99 and not player:hasSkill("tj062__juejin") then
      room:handleAddLoseSkills(player, "tj062__juejin")
    end
  end
end

qianlong:addEffect(fk.GameStart, {
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(qianlong.name) and player:getMark("@tj062__qianlong_daoxin") < 99
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local num = 20
    if player:hasSkill("tj062__weitong") and table.find(room.alive_players, function(p)
      return p ~= player and p.kingdom == "wei"
    end)
    then
      num = 60
      player:broadcastSkillInvoke("tj062__weitong")
      room:notifySkillInvoked(player, "tj062__weitong", "support")
    end
    ChangeDaoxin(player, num)
  end,
})
qianlong:addEffect(fk.Damaged, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qianlong.name) and player:getMark("@tj062__qianlong_daoxin") < 99
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ChangeDaoxin(player, 10 * data.damage)
  end,
})
qianlong:addEffect(fk.Damage, {
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(qianlong.name) and player:getMark("@tj062__qianlong_daoxin") < 99
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ChangeDaoxin(player, 15 * data.damage)
  end,
})
qianlong:addEffect(fk.AfterCardsMove, {
  can_trigger = function (self, event, target, player, data)
    if player:hasSkill(qianlong.name) and player:getMark("@tj062__qianlong_daoxin") < 99 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ChangeDaoxin(player, 5)
  end,
})

return qianlong
