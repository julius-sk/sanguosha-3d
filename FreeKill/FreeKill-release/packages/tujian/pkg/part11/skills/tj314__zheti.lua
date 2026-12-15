-- Unit: 先登死士 (tj314__xiandengsishi) / Skill: 折蹄 (tj314__zheti)  -- original
local S = require "packages.tujian.pkg.summon_util"

local zheti = fk.CreateSkill {
  name = "tj314__zheti",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj314__zheti"] = "折蹄",
  [":tj314__zheti"] = "锁定技，你死亡时，你的上家和下家受到一点无来源的伤害，然后麹义摸两张牌。",
}

zheti:addEffect(fk.Death, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zheti.name, false, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local tos = {}
    local last, nxt = S.neighbors(player) -- 此时自己已算作死亡，按座次找两侧的存活角色
    table.insertIfNeed(tos, last)
    table.insertIfNeed(tos, nxt)
    for _, p in ipairs(tos) do
      if p ~= player and not p.dead then
        room:damage{ to = p, damage = 1, skillName = zheti.name }
      end
    end
    local owner = S.ownerOf(player)
    if owner and not owner.dead then
      owner:drawCards(2, zheti.name)
    end
  end,
})

return zheti
