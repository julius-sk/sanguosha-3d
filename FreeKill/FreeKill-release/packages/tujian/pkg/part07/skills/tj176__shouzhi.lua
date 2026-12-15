-- General: 关樾 (tj176__guanyue) / Skill: 守执 (tj176__shouzhi)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shouzhi.lua (FreeKill community package, GPL-3.0)
local tj176__shouzhi = fk.CreateSkill {
  name = "tj176__shouzhi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj176__shouzhi"] = "守执",
  [":tj176__shouzhi"] = "锁定技，一名角色的回合结束时，若你的手牌数大于/小于你本回合开始时的手牌数，你弃置一张手牌/摸两张牌。",

  ["@tj176__shouzhi-turn"] = "守执",

}

tj176__shouzhi:addEffect(fk.TurnEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj176__shouzhi.name) and player:getMark("@tj176__shouzhi-turn") ~= 0 and
      player:getHandcardNum() ~= tonumber(player:getMark("@tj176__shouzhi-turn"))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = tonumber(player:getMark("@tj176__shouzhi-turn"))
    n = n - player:getHandcardNum()
    player:broadcastSkillInvoke(tj176__shouzhi.name)
    if n > 0 then
      room:notifySkillInvoked(player, tj176__shouzhi.name, "drawcard")
      player:drawCards(2, tj176__shouzhi.name)
    elseif n < 0 then
      room:notifySkillInvoked(player, tj176__shouzhi.name, "negative")
      room:askToDiscard(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj176__shouzhi.name,
        cancelable = false,
      })
    end
  end,
})

tj176__shouzhi:addEffect(fk.TurnStart, {
  can_refresh = function (self, event, target, player, data)
    return player:hasSkill(tj176__shouzhi.name, true) or player:hasSkill("tj176__shouzhiEX", true)
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@tj176__shouzhi-turn", tostring(player:getHandcardNum()))
  end,
})

return tj176__shouzhi
