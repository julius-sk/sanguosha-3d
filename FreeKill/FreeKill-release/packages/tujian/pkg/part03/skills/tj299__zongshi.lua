-- General: tj299__mouliubiao (谋刘表)  Skill: 宗室
-- adapted from tenyear/pkg/tenyear_ex/skills/zongshi.lua (FreeKill community package, GPL-3.0)
-- 新增：准备阶段，若手牌数大于体力值，本回合使用【杀】无次数限制。

local zongshi = fk.CreateSkill {
  name = "tj299__zongshi",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj299__zongshi"] = "宗室",
  [":tj299__zongshi"] = "锁定技，你的手牌上限+X（X为势力数）。准备阶段，若你的手牌数大于体力值，本回合你使用【杀】无次数限制。你的回合外，若你的手牌数大于等于手牌上限，延时锦囊牌或无色牌对你无效。",

  ["@@tj299__zongshi-turn"] = "宗室 杀无限",
}

zongshi:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zongshi.name) and player.room.current ~= player and
      (data.card.color == Card.NoColor or data.card.sub_type == Card.SubtypeDelayedTrick) and
      player:getHandcardNum() >= player:getMaxCards()
  end,
  on_use = function(self, event, target, player, data)
    data:setNullified(player)
  end,
})

zongshi:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zongshi.name) and player.phase == Player.Start and
      player:getHandcardNum() > player.hp
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj299__zongshi-turn", 1)
  end,
})

zongshi:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and card.trueName == "slash" and player:getMark("@@tj299__zongshi-turn") > 0
  end,
})

zongshi:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(zongshi.name) then
      local kingdoms = {}
      for _, p in ipairs(Fk:currentRoom().alive_players) do
        table.insertIfNeed(kingdoms, p.kingdom)
      end
      return #kingdoms
    end
  end,
})

return zongshi
