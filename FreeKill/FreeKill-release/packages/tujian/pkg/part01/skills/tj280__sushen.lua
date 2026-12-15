-- General: tj280__moujiaxu (谋贾诩)  Skill: tj280__sushen (肃身)
-- adapted from tenyear/pkg/tenyear_mou/skills/sushen.lua (GPL-3.0)
local tj280__sushen = fk.CreateSkill {
  name = "tj280__sushen",
  tags = { Skill.Limited },
  related_skills = { "tj280__rushi" },
}

Fk:loadTranslationTable{
  ["tj280__sushen"] = "肃身",
  [":tj280__sushen"] = "限定技，出牌阶段，你可以记录你当前体力值，手牌数和“覆谋”技能状态，然后获得技能“入世”。",

  ["#tj280__sushen"] = "肃身：记录你的体力值、手牌数和“覆谋”的阴阳状态，获得“入世”（可以将状态调整至记录值）",

}

tj280__sushen:addEffect("active", {
  anim_type = "control",
  prompt = "#tj280__sushen",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj280__sushen.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:setPlayerMark(player, "tj280__sushen_hp", player.hp)
    room:setPlayerMark(player, "tj280__sushen_handcardnum", player:getHandcardNum())
    if player:hasSkill("tj280__fumou", true) then
      room:setPlayerMark(player, "tj280__sushen_state", player:getSwitchSkillState("tj280__fumou", false, true))
    end
    room:handleAddLoseSkills(player, "tj280__rushi")
  end,
})

-- AI：满体力且手牌不少于 3 张时记录（之后用“入世”回到这个状态），出牌阶段先于其他牌使用。
tj280__sushen:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 10,
  think = function(self, ai)
    local player = ai.player
    if player.hp >= player.maxHp and player:getHandcardNum() >= 3 then
      return { {}, {} }, 50
    end
  end,
})

return tj280__sushen
