-- General: 神钟会 (tj372__shenzhonghui) / Skill: 独仗 (tj372__duzhang)
-- adapted from tenyear/pkg/tenyear_sp/skills/duzhang.lua (FreeKill community package, GPL-3.0)
local tj372__duzhang = fk.CreateSkill {
  name = "tj372__duzhang",
}

Fk:loadTranslationTable{
  ["tj372__duzhang"] = "独仗",
  [":tj372__duzhang"] = "每回合限一次，当你使用黑色牌指定唯一目标或成为黑色牌的唯一目标后，你摸一张牌并获得1枚“凛”。你的手牌上限+X（X为“凛”的数量）。",

}

--实测时机均在成为目标后（晚于佐定）
tj372__duzhang:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return (data.from == player or data.to == player) and player:hasSkill(tj372__duzhang.name) and
      data:isOnlyTarget(data.to) and data.card.color == Card.Black and
      player:usedSkillTimes(tj372__duzhang.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj372__lin", 1)
    player:drawCards(1, tj372__duzhang.name)
  end,
})

tj372__duzhang:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(tj372__duzhang.name) then
      return player:getMark("@tj372__lin")
    end
  end,
})

-- AI: a free card and a mark
tj372__duzhang:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return tj372__duzhang
