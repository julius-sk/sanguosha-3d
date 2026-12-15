-- General: 王濬 (tj340__wangjun) / Skill: 统业
-- adapted from tenyear/pkg/tenyear_huicui/skills/tongye.lua
local tongye = fk.CreateSkill {
  name = "tj340__tongye",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj340__tongye"] = "统业",
  [":tj340__tongye"] = "锁定技，游戏开始时，或其他角色死亡后，你重新记录场上的势力数。若X不大于：4，你于摸牌阶段多摸4-X张牌且你的手牌上限+3；3，你的攻击范围+3；2，你于出牌阶段内使用【杀】的次数上限+3；1，获得3点护甲（X为你记录的势力数）。",


}

local sepc = {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tongye.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local kingdoms = {}
    for _, p in ipairs(room.alive_players) do
      table.insertIfNeed(kingdoms, p.kingdom)
    end
    room:setPlayerMark(player, tongye.name, #kingdoms)
    if #kingdoms == 1 then
      room:changeShield(player, 3)
    end
  end,
}

tongye:addEffect(fk.GameStart, sepc)
tongye:addEffect(fk.Deathed, sepc)

tongye:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tongye.name) and
      player:getMark(tongye.name) > 0 and player:getMark(tongye.name) < 4
  end,
  on_use = function(self, event, target, player, data)
    data.n = data.n + 4 - player:getMark(tongye.name)
  end,
})

tongye:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(tongye.name) and player:getMark(tongye.name) > 0 and player:getMark(tongye.name) <= 4
    then
      return 3
    end
  end,
})

tongye:addEffect("atkrange", {
  correct_func = function (self, from)
    if from:hasSkill(tongye.name) and from:getMark(tongye.name) > 0 and from:getMark(tongye.name) <= 3
    then
      return 3
    end
  end,
})

tongye:addEffect("targetmod", {
  residue_func = function(self, player, skill, scope)
    if skill.trueName == "slash_skill" and player:hasSkill(tongye.name) and
      player:getMark(tongye.name) > 0 and player:getMark(tongye.name) <= 2
    then
      return 3
    end
  end,
})

return tongye
