-- General: 界杜预 (tj332__jieduyu) / Skill: 武库
-- adapted from mobile/pkg/mobile_shiji/skills/wuku.lua
local wuku = fk.CreateSkill {
  name = "tj332__wuku",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj332__wuku"] = "武库",
  [":tj332__wuku"] = "锁定技，当一名角色使用装备牌或失去装备区的牌时，若你的“武库”标记数小于3，你获得1个“武库”标记。",

  ["@tj332__wuku"] = "武库",

}

wuku:addEffect(fk.CardUsing, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(wuku.name) and data.card.type == Card.TypeEquip and player:getMark("@tj332__wuku") < 3
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj332__wuku")
  end,
})

wuku:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(wuku.name) and player:getMark("@tj332__wuku") < 3 then
      for _, move in ipairs(data) do
        if move.from then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, "@tj332__wuku")
  end,
})

return wuku
