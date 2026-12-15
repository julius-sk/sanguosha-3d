-- General: 严夫人 (tj336__yanfuren) / Skill: 匿伏
-- adapted from tenyear/pkg/tenyear_huicui/skills/nifu.lua
local nifu = fk.CreateSkill {
  name = "tj336__nifu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj336__nifu"] = "匿伏",
  [":tj336__nifu"] = "锁定技，每名角色的回合结束时，你将手牌摸至或弃至你的体力上限。",

}

nifu:addEffect(fk.TurnEnd, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(nifu.name) and player:getHandcardNum() ~= player.maxHp
  end,
  on_use = function(self, event, target, player, data)
    player:broadcastSkillInvoke(nifu.name)
    local room = player.room
    local n = player:getHandcardNum() - player.maxHp
    if n < 0 then
      room:notifySkillInvoked(player, nifu.name, "drawcard")
      player:drawCards(-n, nifu.name)
    else
      room:notifySkillInvoked(player, nifu.name, "negative")
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = nifu.name,
        cancelable = false,
      })
    end
  end,
})

return nifu
