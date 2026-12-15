
local qiangzheng = fk.CreateSkill({
  name = "ofl_qg__qiangzheng",
  tags = { Skill.Compulsory },
})

Fk:loadTranslationTable{
  ["ofl_qg__qiangzheng"] = "强征",
  [":ofl_qg__qiangzheng"] = "锁定技，结束阶段，若有敌方角色的手牌数小于等于2，则你获得其所有手牌。",
}

qiangzheng:addEffect(fk.EventPhaseStart, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qiangzheng.name) and player.phase == Player.Finish and
      table.find(player:getEnemies(), function (p)
        return p:getHandcardNum() < 3 and not p:isKongcheng()
      end)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local moves = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if p:isEnemy(player) and p:getHandcardNum() < 3 and not p:isKongcheng() then
        room:doIndicate(player, { p })
        table.insert(moves, {
          ids = p:getCardIds("h"),
          from = p,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonPrey,
          skillName = qiangzheng.name,
          proposer = player,
        })
      end
    end
    room:moveCards(table.unpack(moves))
  end,
})

return qiangzheng
