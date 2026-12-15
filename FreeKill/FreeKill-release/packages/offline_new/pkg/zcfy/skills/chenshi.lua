
local chenshi = fk.CreateSkill{
  name = "sxfy__chenshiz",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable {
  ["sxfy__chenshiz"] = "瞋视",
  [":sxfy__chenshiz"] = "锁定技，你使用黑色【杀】可以额外指定勾玉颜色与你不同的角色为目标；"..
  "当你造成了至少3点伤害后，你回复1点体力并<a href='#RuMoDesc'><font color='red'>入魔</font></a>，然后你使用【杀】无次数限制。",
}

---@param p ServerPlayer
---@return "green" | "yellow" | "red"
local function getHpColor(p)
  local r = p.hp * 3
  return r > 2 * p.maxHp and "green" or r > p.maxHp and "yellow" or "red"
end

chenshi:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  audio_index = 2,
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(chenshi.name) and
      data.card.trueName == "slash" and data.card.color == Card.Black then
      local color = getHpColor(player)
      return table.find(data:getExtraTargets({ bypass_distances = true }), function(p)
        return color ~= getHpColor(p)
      end) ~= nil
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local color = getHpColor(player)
    local tos = table.filter(data:getExtraTargets({ bypass_distances = true }), function(p)
      return color ~= getHpColor(p)
    end)
    if #tos > 0 then
      tos = room:askToChoosePlayers(player, {
        targets = tos,
        min_num = 1,
        max_num = #tos,
        prompt = "#chenshiz-choose:::"..data.card:toLogString(),
        skill_name = chenshi.name,
        cancelable = true,
      })
      if #tos > 0 then
        data:addTarget(tos)
      end
    end
  end,
})

chenshi:addEffect(fk.Damage, {
  audio_index = 3,
  anim_type = "big",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chenshi.name) and
      not player:hasSkill("#rumo", true) and player:getMark(chenshi.name) >= 3
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, chenshi.name, 0)
    room:handleAddLoseSkills(player, "#rumo", nil, false, true)
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(chenshi.name, true) and
      not player:hasSkill("#rumo", true)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addPlayerMark(player, chenshi.name, data.damage)
  end,
})

chenshi:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return player:hasSkill("#rumo", true) and player:usedSkillTimes(chenshi.name, Player.HistoryGame) > 0 and
      card and card.trueName == "slash"
  end,
})

return chenshi
