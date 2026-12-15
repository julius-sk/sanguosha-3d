-- General: tj353__zhugejing (诸葛京)  Skill: 祖荫
-- adapted from tenyear/pkg/tenyear_huicui/skills/zuyin.lua (FreeKill community package, GPL-3.0)

local tj353__zuyin = fk.CreateSkill {
  name = "tj353__zuyin",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj353__zuyin"] = "祖荫",
  [":tj353__zuyin"] = "锁定技，当你成为其他角色使用【杀】或普通锦囊牌的目标后，若你的武将牌上：没有同名牌，你令本局游戏“研作”的限制次数+1（至多为3），此牌结算完成后置于你的武将牌上；有同名牌，你令此牌无效并将武将牌上的所有同名牌置入弃牌堆并摸一张牌。",

}

tj353__zuyin:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj353__zuyin.name) and data.from ~= player and
      (data.card.trueName == "slash" or data.card:isCommonTrick())
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getPile("tj353__yanzuo"), function(id)
      return Fk:getCardById(id).trueName == data.card.trueName
    end)
    if #cards > 0 then
      data.use:setNullified()
      room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj353__zuyin.name, nil, true, player)
      if not player.dead then
        player:drawCards(1, tj353__zuyin.name)
      end
    else
      if player:hasSkill("tj353__yanzuo", true) and player:getMark(tj353__zuyin.name) < 2 then
        room:addPlayerMark(player, tj353__zuyin.name, 1)
      end
      -- 牌面：此牌结算完成后置于你的武将牌上（官方是从牌堆/弃牌堆另找一张同名牌）
      -- 注意：要写在 data.extra_data 上（它才是整次使用共用的那张表）
      data.extra_data = data.extra_data or {}
      data.extra_data.tj353__zuyin = data.extra_data.tj353__zuyin or {}
      table.insertIfNeed(data.extra_data.tj353__zuyin, player.id)
    end
  end,
})

tj353__zuyin:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and data.extra_data and data.extra_data.tj353__zuyin and
      table.contains(data.extra_data.tj353__zuyin, player.id) and
      #player.room:getSubcardsByRule(data.card, { Card.Processing }) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:addToPile("tj353__yanzuo", player.room:getSubcardsByRule(data.card, { Card.Processing }), true, tj353__zuyin.name, player)
  end,
})

return tj353__zuyin
