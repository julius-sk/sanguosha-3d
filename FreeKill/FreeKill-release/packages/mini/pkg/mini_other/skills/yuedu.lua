
local yuedu = fk.CreateSkill {
  name = "mini__yuedu",
  derived_piles = "mini__wenzhang",
}

Fk:loadTranslationTable{
  ["mini__yuedu"] = "阅读",
  [":mini__yuedu"] = "每回合限一次，其他角色使用的基本牌或普通锦囊牌结算后，你可以将此牌置于你的武将牌上，标记为“文章”。",

  ["#mini__yuedu-invoke"] = "阅读：你可以将 %arg 置于你的武将牌上",
  ["mini__wenzhang"] = "文章",
}

yuedu:addEffect(fk.CardUseFinished, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(yuedu.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      player.room:getCardArea(data.card) == Card.Processing and
      player:usedSkillTimes(yuedu.name, Player.HistoryTurn) == 0
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = yuedu.name,
      prompt = "#mini__yuedu-invoke:::"..data.card:toLogString()
    })
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile("mini__wenzhang", data.card, true, yuedu.name, player)
  end,
})

return yuedu
