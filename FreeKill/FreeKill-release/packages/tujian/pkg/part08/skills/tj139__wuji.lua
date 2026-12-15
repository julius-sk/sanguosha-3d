-- General: 关银屏 (tj139__guanyinping)
-- Skill: 武继 (tj139__wuji)
-- adapted from ol/pkg/xinghe/skills/wuji.lua

local wuji = fk.CreateSkill{
  name = "tj139__wuji",
  tags = { Skill.Wake },
}

Fk:loadTranslationTable{
  ["tj139__wuji"] = "武继",
  [":tj139__wuji"] = "觉醒技，当你进入濒死时，你加1点体力上限并回复至1点体力，然后从牌堆、弃牌堆或场上获得【青龙偃月刀】并于本回合结束后获得一个额外回合。",

}

wuji:addEffect(fk.EnterDying, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wuji.name) and
      player:usedSkillTimes(wuji.name, Player.HistoryGame) == 0
  end,
  can_wake = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:changeMaxHp(player, 1)
    if player.dead then return end
    if player.hp < 1 then
      room:recover{
        who = player,
        num = 1 - player.hp,
        recoverBy = player,
        skillName = wuji.name,
      }
      if player.dead then return end
    end
    local ids = {}
    for _, id in ipairs(Fk:getAllCardIds()) do
      if Fk:getCardById(id).name == "blade" and
        table.contains({Card.DrawPile, Card.DiscardPile, Card.PlayerEquip}, room:getCardArea(id)) then
        table.insert(ids, id)
      end
    end
    if #ids > 0 then
      room:moveCardTo(table.random(ids, 1), Card.PlayerHand, player, fk.ReasonPrey, wuji.name, nil, true, player)
    end
    if not player.dead then
      player:gainAnExtraTurn(true, wuji.name)
    end
  end,
})

return wuji
