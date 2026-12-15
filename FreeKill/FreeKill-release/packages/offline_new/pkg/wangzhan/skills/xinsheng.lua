
local xinsheng = fk.CreateSkill {
  name = "wzzz__xinsheng",
}

Fk:loadTranslationTable {
  ["wzzz__xinsheng"] = "新生",
  [":wzzz__xinsheng"] = "当你受到1点伤害后，你可以将一张未加入游戏的武将牌扣置为“化身”。",

  ["$wzzz__xinsheng1"] = "魂聚则生，魂散则弃。",
  ["$wzzz__xinsheng2"] = "魂羽化游，以辅四方。",
}

local U = require("packages.utility.utility")

local huashen_blacklist = {
  -- imba
  "zuoci", "wzzz__zuoci", "qyt__dianwei", "starsp__xiahoudun",
  -- haven't available skill
  "js__huangzhong", "olz__wangyun",
}

local function Gethuashen(player, n)
  local room = player.room
  local generals = table.filter(room.general_pile, function (name)
    return not table.contains(huashen_blacklist, name)
  end)
  local mark = U.getPrivateMark(player, "&wzzz__huashen")
  for _ = 1, n do
    if #generals == 0 then break end
    local g = table.remove(generals, math.random(#generals))
    table.insert(mark, g)
    table.removeOne(room.general_pile, g)
  end
  U.setPrivateMark(player, "&wzzz__huashen", mark)
end

xinsheng:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(xinsheng.name) and player:hasSkill("wzzz__huashen", true)
  end,
  on_use = function(self, event, target, player, data)
    Gethuashen(player, 1)
  end,
})

xinsheng:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return xinsheng
