-- General: 虞翻 (tj219__yufan) / Skill: 纵玄
-- original
local zongxuan = fk.CreateSkill {
  name = "tj219__zongxuan",
}

Fk:loadTranslationTable{
  ["tj219__zongxuan"] = "纵玄",
  [":tj219__zongxuan"] = "①当你成为基本牌或锦囊牌的目标后，你可以摸一张牌； ②一名角色的结束阶段，你弃置本回合以此法摸的所有牌。",
  ["@@tj219__zongxuan-inhand-turn"] = "纵玄",
}

local MARK = "@@tj219__zongxuan-inhand-turn"

zongxuan:addEffect(fk.TargetConfirmed, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zongxuan.name) and
      (data.card.type == Card.TypeBasic or data.card.type == Card.TypeTrick)
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, zongxuan.name, "top", MARK)
  end,
})

zongxuan:addEffect(fk.EventPhaseStart, {
  is_delay_effect = true,
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target.phase == Player.Finish and not player.dead and
      table.find(player:getCardIds("h"), function(id)
        return Fk:getCardById(id):getMark(MARK) > 0
      end)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local cards = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark(MARK) > 0 and not player:prohibitDiscard(id)
    end)
    if #cards > 0 then
      player.room:throwCard(cards, zongxuan.name, player, player)
    end
  end,
})

-- 纯收益：摸的牌本回合可用来响应，结束阶段弃置时还能触发「直言」
zongxuan:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return zongxuan
