---@class miniUtil : Object
---@field public changeRhyme fun(player: ServerPlayer, skillName: string, scope?: integer)
local miniUtil = {}

---韵律技转韵
---@param player ServerPlayer
---@param skillName string
---@param scope? integer
miniUtil.changeRhyme = function(player, skillName, scope)
  scope = scope or Player.HistoryPhase
  player.room:setPlayerMark(player, MarkEnum.SwithSkillPreName .. skillName, player:getSwitchSkillState(skillName, true))
  player.room:notifySkillInvoked(player, skillName, "switch")
  player:setSkillUseHistory(skillName, 0, scope)
end

--- MolueChangeData 谋略值的数据
---@class MolueChangeDataSpec
---@field public who ServerPlayer @ 谋略值变动的角色
---@field public num integer @ 变动的谋略值

---@class miniUtil.MolueChangeData: MolueChangeDataSpec, TriggerData
miniUtil.MolueChangeData = TriggerData:subclass("MolueChangeData")

--- 谋略值 TriggerEvent
---@class miniUtil.MolueChangeTE: TriggerEvent
---@field public data miniUtil.MolueChangeData
miniUtil.MolueChangeTE = TriggerEvent:subclass("MolueChangeEvent")

--- 谋略值改变后
---@class miniUtil.MolueChanged: miniUtil.MolueChangeTE
miniUtil.MolueChanged = miniUtil.MolueChangeTE:subclass("miniUtil.MolueChanged")

---@alias MolueChangeTrigFunc fun(self: TriggerSkill, event: miniUtil.MolueChangeTE,
---  target: ServerPlayer, player: ServerPlayer, data: miniUtil.MolueChangeData):any

---@class SkillSkeleton
---@field public addEffect fun(self: SkillSkeleton, key: miniUtil.MolueChangeTE,
---  data: TrigSkelSpec<MolueChangeTrigFunc>, attr: TrigSkelAttribute?): SkillSkeleton

--- 谋略值变更 GameEvent
miniUtil.MolueChangeEvent = "MolueChange"

miniUtil.MoulueMark = "@mini_moulue"

Fk:addGameEvent(miniUtil.MolueChangeEvent, nil, function (self)
  local molueChangeData = self.data ---@class MolueChangeDataSpec
  local room = self.room ---@type Room
  local who = molueChangeData.who
  local num = molueChangeData.num

  local n = who:getMark("@mini_moulue") or 0
  local new_n = math.min(math.max(n + num, 0), 5)
  room:setPlayerMark(who, "@mini_moulue", new_n)
  room:sendLog{
    type = num > 0 and "#addMoulue" or "#minusMoulue",
    from = who.id,
    arg = math.abs(num),
    arg2 = new_n,
  }
  room:handleAddLoseSkills(who, who:getMark("@mini_moulue") > 0 and "miaoji" or "-miaoji", nil, false, true)

  room.logic:trigger(miniUtil.MolueChanged, who, molueChangeData)
end)

--- 加减谋略值
---@param player ServerPlayer @ 角色
---@param num integer @ 加减值，负为减
---@return miniUtil.MolueChangeData?
miniUtil.handleMoulue = function(player, num)
  local moulue = player:getMark("@mini_moulue") or 0
  if num > 0 then
    num = math.min(5 - moulue, num)
  elseif num < 0 then
    num = math.max(-moulue, num)
  end
  if num == 0 then return end

  local molueChangeData = miniUtil.MolueChangeData:new{
    who = player,
    num = num,
  }
  local event = GameEvent[miniUtil.MolueChangeEvent]:create(molueChangeData)
  local _, ret = event:exec()
  return molueChangeData
end

Fk:loadTranslationTable{
  ["@mini_moulue"] = "谋略值",
  ["@mini_moulue_discount"] = "谋略值消耗-",
  ["#addMoulue"] = "%from 加了 %arg 点谋略值，现在的谋略值为 %arg2 点",
  ["#minusMoulue"] = "%from 减了 %arg 点谋略值，现在的谋略值为 %arg2 点",
}

--- 奋武技加计数
---@param skel any
miniUtil.addForceSkillEffect = function(skel)
  local markName = skel.name .. "_force_times-round"
  local forceRecordSpec = {
    can_refresh = function(self, event, target, player, data)
      return target == player and player:getMark(markName) < 4
    end,
    on_refresh = function (self, event, target, player, data)
      local n = math.min(player:getMark(markName) + data.damage, 4)
      player.room:setPlayerMark(player, markName, n)
    end,
  }

  skel:addEffect(fk.Damage, forceRecordSpec)

  skel:addEffect(fk.Damaged, forceRecordSpec)
end

-- 移志技状态标记
miniUtil.AmbitionStateMark = "@AmbitionStateMark_"

-- 移志技状态：昔
miniUtil.AmbitionPast = "AmbitionPast"
-- 移志技状态：今
miniUtil.AmbitionNow = "AmbitionNow"

Fk:loadTranslationTable{
  ["AmbitionPast"] = "昔",
  ["AmbitionNow"] = "今",
}

-- 获取完整移志技状态标记名
---@param skillName string
---@return string
miniUtil.getAmbitionMarkFullName = function(skillName)
  return miniUtil.AmbitionStateMark .. skillName .. "-noclear"
end

-- 获取移志技状态
---@param player Player
---@param skillName string
---@return string
miniUtil.getAmbitionSkillState = function(player, skillName)
  return player:getMark(miniUtil.getAmbitionMarkFullName(skillName))
end

-- 是否可移志
---@param player Player
---@param skillName string
---@return boolean
miniUtil.canChangeAmbition = function(player, skillName)
  assert(Fk.skills[skillName]:hasTag(Skill.Ambition))
  return player:getMark(skillName.."_ambition_changed-noclear") == 0
end

-- 移志
---@param player ServerPlayer
---@param skillName string
---@param ignoreLimitation? boolean 是否无视移志次数限制，默认否
---@return boolean
miniUtil.changeAmbition = function(player, skillName, ignoreLimitation)
  assert(Fk.skills[skillName]:hasTag(Skill.Ambition))
  if not ignoreLimitation then
    if player:getMark(skillName.."_ambition_changed-noclear") > 0 then
      return false
    else
      player.room:setPlayerMark(player, skillName.."_ambition_changed-noclear", 1)
    end
  end

  local ambitionState = miniUtil.getAmbitionSkillState(player, skillName)
  ambitionState = ambitionState == miniUtil.AmbitionPast and miniUtil.AmbitionNow or miniUtil.AmbitionPast
  player.room:setPlayerMark(player, miniUtil.getAmbitionMarkFullName(skillName), ambitionState)
  return true
end

-- 处理移志技获得或失去时的移志技状态标记
---@param player ServerPlayer
---@param skillName string
---@param toLose? boolean
---@return nil
miniUtil.handleAmbitionSkillAcquireOrLose = function(player, skillName, toLose)
  local fullName = miniUtil.getAmbitionMarkFullName(skillName)
  if toLose then
    player.room:setPlayerMark(player, fullName, 0)
  else
    player.room:setPlayerMark(player, fullName, miniUtil.AmbitionPast)
  end
end

return miniUtil
