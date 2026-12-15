-- Unit: 白马义从 / Skill: 逐虏 (tj295__zhulu)  -- original
local S = require "packages.tujian.pkg.summon_util"

local zhulu = fk.CreateSkill {
  name = "tj295__zhulu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj295__zhulu"] = "逐虏",
  [":tj295__zhulu"] = "阵法技，锁定技，被你围攻的角色于回合外失去装备牌时，你视为对其使用一张【万箭齐发】。当你死亡时，公孙瓒获得此技能。",
}

zhulu:addEffect(fk.AfterCardsMove, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(zhulu.name) then return false end
    local tos = {}
    for _, move in ipairs(data) do
      local p = move.from
      if p and not p.dead and p ~= player and player.room.current ~= p and S.siegePartner(player, p) and
        table.find(move.moveInfo, function(info) return info.fromArea == Card.PlayerEquip end) then
        table.insertIfNeed(tos, p)
      end
    end
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(event:getCostData(self).tos) do
      if player.dead then break end
      if not p.dead then
        local card = Fk:cloneCard("archery_attack")
        card.skillName = zhulu.name
        if not player:isProhibited(p, card) then
          room:useVirtualCard("archery_attack", nil, player, { p }, zhulu.name, true)
        end
      end
    end
  end,
})

return zhulu
