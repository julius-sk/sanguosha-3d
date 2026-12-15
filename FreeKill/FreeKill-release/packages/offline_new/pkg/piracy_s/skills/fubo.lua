

local fubo = fk.CreateSkill{
  name = "ofl__fubo",
}

Fk:loadTranslationTable{
  ["ofl__fubo"] = "伏波",
  [":ofl__fubo"] = "出牌阶段开始时，你视为使用一张【以逸待劳】。",
}

local H = require "packages.hegemony.util"

fubo:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fubo.name) and player.phase == Player.Play and
      player:canUse(Fk:cloneCard("await_exhausted", nil, nil, fubo.name))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function(p) return
      H.compareKingdomWith(p, player)
    end)
    room:useVirtualCard("await_exhausted", nil, player, targets, fubo.name)
  end,
})

return fubo
