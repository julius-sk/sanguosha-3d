local qianchong = fk.CreateSkill {
  name = "mini__qianchong",
  tags = { Skill.Compulsory },
  related_skills = { "weimu", "mingzhe" },
}

Fk:loadTranslationTable{
  ["mini__qianchong"] = "谦冲",
  [":mini__qianchong"] = "锁定技，如果你的装备区内有黑色牌，则你拥有〖帷幕〗；如果你装备区内有红色牌，则你拥有〖明哲〗。出牌阶段开始时，"..
  "若你装备区里牌的颜色数不为1，则你此阶段内使用牌无次数和距离限制。",

  ["@mini__qianchong-phase"] = "谦冲",

  ["$mini__qianchong1"] = "谦和只为本，进取方为道",
}

qianchong:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(qianchong.name) and player.phase == Player.Play then
      local colors = {}
      for _, id in ipairs(player:getCardIds("e")) do
        table.insertIfNeed(colors, Fk:getCardById(id).color)
      end
      table.removeOne(colors, Card.NoColor)
      return #colors ~= 1
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@mini__qianchong-phase")
  end,
})

qianchong:addEffect("targetmod", {
  bypass_distances = function (self, player, skill, card, to)
    return player:getMark("@mini__qianchong-phase") > 0 and card
  end,
  bypass_times = function (self, player, skill, scope, card, to)
    return player:getMark("@mini__qianchong-phase") > 0 and card
  end,
})

local qianchongHandleSkills = function(self, player)
  local room = player.room
  local equips = player:getCardIds("e")
  local hasweimu = player:hasSkill(qianchong.name, true, true) and #equips > 0 and table.find(equips, function (id)
    return Fk:getCardById(id).color == Card.Black
  end)
  local hasmingzhe = player:hasSkill(qianchong.name, true, true) and #equips > 0 and table.find(equips, function (id)
    return Fk:getCardById(id).color == Card.Red
  end)

  local qianchong_skills = player:getTableMark("qianchong_skills")
  local skillchange = {}
  if hasweimu and not player:hasSkill("weimu", true, true) then
    table.insert(skillchange, "weimu")
    table.insertIfNeed(qianchong_skills, "weimu")
  elseif not hasweimu and player:hasSkill("weimu", true, true) and table.contains(qianchong_skills, "weimu") then
    table.insert(skillchange, "-weimu")
    table.removeOne(qianchong_skills, "mingzhe")
  end
  if hasmingzhe and not player:hasSkill("mingzhe", true, true) then
    table.insert(skillchange, "mingzhe")
    table.insertIfNeed(qianchong_skills, "mingzhe")
  elseif not hasmingzhe and player:hasSkill("mingzhe", true, true) and table.contains(qianchong_skills, "mingzhe") then
    table.insert(skillchange, "-mingzhe")
    table.removeOne(qianchong_skills, "mingzhe")
  end
  if #skillchange > 0 then
    room:handleAddLoseSkills(player, table.concat(skillchange, "|"), nil, true, false)
    room:setPlayerMark(player, "qianchong_skills", qianchong_skills)
  end
end

qianchong:addEffect(fk.AfterCardsMove, {
  can_refresh = Util.TrueFunc,
  on_refresh = function(self, event, target, player, data)
    qianchongHandleSkills(self, player)
  end,
})

qianchong:addAcquireEffect(qianchongHandleSkills)

qianchong:addLoseEffect(qianchongHandleSkills)

return qianchong
