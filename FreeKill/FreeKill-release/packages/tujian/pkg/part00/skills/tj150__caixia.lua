-- General: 许靖 (tj150__xujing)
-- Skill: 才瑕 (tj150__caixia)
-- adapted from tenyear/pkg/tenyear_huicui/skills/caixia.lua (GPL-3.0)
local tj150__caixia = fk.CreateSkill {
  name = "tj150__caixia",
}

Fk:loadTranslationTable{
  ["tj150__caixia"] = "才瑕",
  [":tj150__caixia"] = "当你造成或受到伤害后，你可以摸至多X张牌（X为游戏人数且至多为5），此技能失效直到你累计使用等量张牌。",

  ["#tj150__caixia-draw"] = "才瑕：你可以摸至多%arg张牌，此技能失效直到你使用等量张牌",
  ["@tj150__caixia"] = "才瑕",
}

local spec = {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj150__caixia.name) and player:getMark("@tj150__caixia") == 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choices = {}
    for i = 1, math.min(5, #room.players), 1 do
      table.insert(choices, tostring(i))
    end
    table.insert(choices, "Cancel")
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj150__caixia.name,
      prompt = "#tj150__caixia-draw:::"..math.min(5, #room.players),
    })
    if choice ~= "Cancel" then
      event:setCostData(self, {choice = tonumber(choice)})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = event:getCostData(self).choice
    room:setPlayerMark(player, "@tj150__caixia", n)
    room:invalidateSkill(player, tj150__caixia.name)
    player:drawCards(n, tj150__caixia.name)
  end,
}

tj150__caixia:addEffect(fk.Damage, spec)
tj150__caixia:addEffect(fk.Damaged, spec)

tj150__caixia:addEffect(fk.CardUsing, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    if player ~= target or player:getMark("@tj150__caixia") == 0 then return end
    local skillName = tj150__caixia.name
    --FIXME：须无视自身的封锁，这种写法很愚蠢
    local record = player:getTableMark(MarkEnum.InvalidSkills)
    if record[skillName] and table.contains(record[skillName], skillName) then
      local room = player.room
      room:validateSkill(player, skillName)
      local can_invoke = player:hasSkill(skillName)
      room:invalidateSkill(player, skillName)
      return can_invoke
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@tj150__caixia")
    if player:getMark("@tj150__caixia") < 1 then
      room:validateSkill(player, tj150__caixia.name)
    end
  end,
})

tj150__caixia:addLoseEffect(function (self, player, is_death)
  local room = player.room
  room:validateSkill(player, tj150__caixia.name)
  room:setPlayerMark(player, "@tj150__caixia", 0)
end)

-- AI：手牌少时多摸，手牌多时少摸（摸得越多失效越久）
tj150__caixia:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local want = math.max(1, 4 - ai.player:getHandcardNum())
    local best
    for _, c in ipairs(choices) do
      local n = tonumber(c)
      if n and n <= want then best = c end
    end
    return { best or choices[1] }, 1
  end,
})

return tj150__caixia
