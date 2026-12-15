-- General: 武诸葛亮 (tj102__wuzhugeliang) / Skill: 尽瘁 (tj102__jincui)
-- adapted from tenyear/pkg/tenyear_sp/skills/jincui.lua (FreeKill community package, GPL-3.0)
local tj102__jincui = fk.CreateSkill {
  name = "tj102__jincui",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj102__jincui"] = "尽瘁",
  [":tj102__jincui"] = "锁定技，游戏开始时，你将手牌摸至七张。准备阶段，你将体力值调整为（10-弃牌堆里点数7的牌的数量）（最大为你的体力上限，最小为1），然后你观看牌堆顶的X张牌，将这些牌以任意顺序置于牌堆顶或牌堆底（X为你的体力值）。",

}

tj102__jincui:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj102__jincui.name) and player.phase == Player.Start
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 10 - #table.filter(room.discard_pile, function (id)
      return Fk:getCardById(id).number == 7
    end)
    room:setPlayerProperty(player, "hp", math.min(player.maxHp, math.max(n, 1)))
    if player.dead or player.hp < 1 then return end
    room:askToGuanxing(player, {
      cards = room:getNCards(player.hp),
      skill_name = tj102__jincui.name,
    })
  end,
})

tj102__jincui:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj102__jincui.name) and player:getHandcardNum() < 7
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:notifySkillInvoked(player, tj102__jincui.name, "drawcard")
    player:broadcastSkillInvoke(tj102__jincui.name)
    local n = 7 - player:getHandcardNum()
    if n > 0 then
      player:drawCards(n, tj102__jincui.name)
    end
  end,
})

return tj102__jincui
