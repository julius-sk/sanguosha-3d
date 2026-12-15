-- General: 魔貂蝉 (tj272__modiaochan) / Skill: 闭月 (tj272__biyue)
-- adapted from mobile/pkg/mobile_mougong/skills/biyue.lua (FreeKill community package, GPL-3.0)
local biyue = fk.CreateSkill({
  name = "tj272__biyue",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["tj272__biyue"] = "闭月",
  [":tj272__biyue"] = "锁定技，你和“幻惑”角色的结束阶段，你摸X张牌（X为本回合受到伤害的角色数+1）。",

}

biyue:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(biyue.name) and target.phase == Player.Finish and
      (target == player or table.contains(player:getTableMark("tj272__huanhuo_tos"), target.id))
  end,
  on_use = function(self, event, target, player, data)
    local targets = {}
    player.room.logic:getActualDamageEvents(999, function(e)
      table.insertIfNeed(targets, e.data.to)
      return false
    end, Player.HistoryTurn)
    player:drawCards(1 + #targets, biyue.name)
  end,
})

return biyue
