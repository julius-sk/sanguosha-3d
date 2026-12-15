-- General: 蔡邕 (tj319__caiyong) / Skill: 通博 (tj319__tongbo)
-- adapted from yj/pkg/yj2017/skills/tongbo.lua (FreeKill community package, GPL-3.0)
local tj319__tongbo = fk.CreateSkill {
  name = "tj319__tongbo",
}

Fk:loadTranslationTable{
  ["tj319__tongbo"] = "通博",
  [":tj319__tongbo"] = "摸牌阶段结束时，你可以用任意张牌替换等量的“书”，然后若你的“书”包含四种花色，你于你的回合结束时获得一个额外的摸牌阶段。",

  ["#tj319__tongbo-give"] = "通博：将所有“书”分配给其他角色",

}

tj319__tongbo:addEffect(fk.EventPhaseEnd, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj319__tongbo.name) and player.phase == Player.Draw and
      #player:getPile("$tj319__book") > 0 and not player:isNude()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local piles = room:askToArrangeCards(player, {
      skill_name = tj319__tongbo.name,
      card_map = {"$tj319__book", player:getPile("$tj319__book"), player.general, player:getCardIds("he")},
    })
    if table.every(piles[1], function (id)
      return table.contains(player:getPile("$tj319__book"), id)
    end) then return false end
    room:swapCardsWithPile(player, piles[1], piles[2], tj319__tongbo.name, "$tj319__book")
    if player.dead or #player:getPile("$tj319__book") < 4 then return end
    local suits = {1, 2, 3, 4}
    for _, id in ipairs(player:getPile("$tj319__book")) do
      table.removeOne(suits, Fk:getCardById(id).suit)
    end
    if #suits > 0 then return end
    -- 图鉴版：四种花色齐全 -> 你的回合结束时获得一个额外的摸牌阶段
    room:setPlayerMark(player, "tj319__tongbo-turn", 1)
  end,
})

tj319__tongbo:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and player:getMark("tj319__tongbo-turn") > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "tj319__tongbo-turn", 0)
    player:gainAnExtraPhase(Player.Draw, tj319__tongbo.name)
  end,
})

tj319__tongbo:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj319__tongbo
