
local zhuoming = fk.CreateSkill {
  name = "zhuoming",
}

Fk:loadTranslationTable{
  ["zhuoming"] = "濯名",
  [":zhuoming"] = "当你每回合首次造成或受到伤害时，你可以令一名其他角色获得一个“评鉴”技能，直到其发动此技能；"..
  "有角色失去一个“评鉴”技能后，你摸一张牌。",

  ["#zhuoming-choose"] = "濯名：你可以令一名其他角色获得一个“评鉴”技能",
  ["#zhuoming-choice"] = "濯名：选择令 %dest 获得的技能",

  ["$zhuoming1"] = "天下方乱，吾欲濯君清名，以长道业。",
  ["$zhuoming2"] = "荐之如龙之升，恶之似堕于渊。",
}

local U = require "packages.utility.utility"

local spec = {
  anim_type = "support",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return p:getMark(zhuoming.name) == 0 or not p:hasSkill(p:getTableMark(zhuoming.name)[2], true)
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = zhuoming.name,
      prompt = "#zhuoming-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local skills = table.filter(player:getTableMark("shilunx"), function (s)
      return player:hasSkill(s, true)
    end)
    if #skills == 0 then return end
    local skill = U.askToChooseSkills(player, {
      skill_name = zhuoming.name,
      skills = skills,
      prompt = "#zhuoming-choice::"..to.id,
    })[1]

    room:setPlayerMark(to, zhuoming.name, { player, skill })
    room:handleAddLoseSkills(player, "-" .. skill)

    if to:isAlive() and not to:hasSkill(skill, true) then
      room:handleAddLoseSkills(to, skill)
      if table.contains({ "guangu", "qianfux", "kudu", "fenchao" }, skill) then
        to:clearSkillHistory(skill)
      end

      local mark = to:getTableMark("shilunx")
      table.insertIfNeed(mark, skill)
      room:setPlayerMark(to, "shilunx", mark)
    end
  end,
}

zhuoming:addEffect(fk.DamageCaused, {
  anim_type = spec.type,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(zhuoming.name) and
      player:usedEffectTimes(self.name) == 0 and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.from == player
      end) == 0 and
      data.damage > 0 and
      table.find(player:getTableMark("shilunx"), function (s)
        return player:hasSkill(s, true)
      end) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

zhuoming:addEffect(fk.DamageInflicted, {
  anim_type = spec.type,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(zhuoming.name) and
      player:usedEffectTimes(self.name) == 0 and
      #player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.to == player
      end) == 0 and
      data.damage > 0 and
      table.find(player:getTableMark("shilunx"), function (s)
        return player:hasSkill(s, true)
      end) and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

zhuoming:addEffect(fk.AfterSkillEffect, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.skill:getSkeleton().name == player:getTableMark(zhuoming.name)[2]
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    --回到许劭的技能池
    local src = player:getTableMark(zhuoming.name)[1]
    room:addTableMarkIfNeed(src, "shilunx_pool", data.skill:getSkeleton().name)
    room:setPlayerMark(player, zhuoming.name, 0)
    room:handleAddLoseSkills(player, "-"..data.skill:getSkeleton().name)
  end,
})

zhuoming:addEffect(fk.EventLoseSkill, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(zhuoming.name) and
      table.contains(Fk.skill_skels["shilunx"].pingjian_skills, data.skill.name)
  end,
  on_cost = Util.TrueFunc,
  on_use = function (self, event, target, player, data)
    player:drawCards(1, zhuoming.name)
  end,
})

return zhuoming
