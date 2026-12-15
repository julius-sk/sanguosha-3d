-- General: 杨修 (tj036__yangxiu)
-- Skill: 啖酪 (tj036__danlao)
-- adapted from sp/pkg/sp/skills/danlao.lua

local tj036__danlao = fk.CreateSkill {
  name = "tj036__danlao",
}

Fk:loadTranslationTable{
  ["tj036__danlao"] = "啖酪",
  [":tj036__danlao"] = "当你成为锦囊牌的目标后，若你不是此牌的唯一目标，你可以摸一张牌，然后此牌对你无效。",

}

tj036__danlao:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj036__danlao.name) and data.card.type == Card.TypeTrick and
      #data.use.tos > 1
  end,
  on_use = function(self, event, target, player, data)
    data.use.nullifiedTargets = data.use.nullifiedTargets or {}
    table.insertIfNeed(data.use.nullifiedTargets, player)
    player:drawCards(1, tj036__danlao.name)
  end,
})

-- AI：总是发动，除非是自己受伤时的【桃园结义】
tj036__danlao:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = e and e.data.card
    return not (card and card.trueName == "god_salvation" and ai.player:isWounded())
  end,
})

return tj036__danlao
