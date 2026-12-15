-- General: 谋秦宓 (tj157__mouqinmi) / Skill: 谏征
-- adapted from yj/pkg/yj2017/skills/jianzheng.lua
local jianzheng = fk.CreateSkill {
  name = "tj157__jianzheng",
}

Fk:loadTranslationTable{
  ["tj157__jianzheng"] = "谏征",
  [":tj157__jianzheng"] = "当其他角色使用【杀】指定目标时，若你在其攻击范围内且你不是目标，你可以将一张手牌置于牌堆顶，取消所有目标，然后若此【杀】不为黑色，你成为目标。",

  ["#tj157__jianzheng-invoke"] = "谏征：%dest 使用%arg，你可以将一张手牌置于牌堆顶取消所有目标",

}

jianzheng:addEffect(fk.TargetSpecifying, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(jianzheng.name) and data.card.trueName == "slash" and data.firstTarget and
      target:inMyAttackRange(player) and not table.contains(data.use.tos, player) and not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToCards(player, {
      skill_name = jianzheng.name,
      min_num = 1,
      max_num = 1,
      include_equip = false,
      prompt = "#tj157__jianzheng-invoke::"..target.id..":"..data.card:toLogString(),
      cancelable = true,
    })
    if #card > 0 then
      event:setCostData(self, {tos = {target}, cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCards({
      ids = event:getCostData(self).cards,
      from = player,
      fromArea = Card.PlayerHand,
      toArea = Card.DrawPile,
      moveReason = fk.ReasonPut,
      skillName = jianzheng.name,
    })
    data:cancelAllTarget()
    if not player.dead and data.card.color ~= Card.Black and not data.from:isProhibited(player, data.card) then
      data:addTarget(player, nil, true)
    end
  end,
})

-- AI: cancel an enemy's 【杀】 aimed at friends, paying my cheapest hand card. A non-black 【杀】 then targets me,
-- so for those I need a 【闪】 in hand or hp >= 3.
jianzheng:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local me = ai.player
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not e or not ai:isEnemy(e.data.from) then return {}, 0 end
    if not table.find(e.data.tos, function(p) return ai:isFriend(p) end) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local jink = table.find(cards, function(id) return Fk:getCardById(id).trueName == "jink" end)
    if e.data.card.color ~= Card.Black and not (me.hp >= 3 or (jink and #cards >= 2)) then return {}, 0 end
    local pick = table.find(cards, function(id) return id ~= jink end) or cards[1]
    return { pick }, 1
  end,
})

return jianzheng
