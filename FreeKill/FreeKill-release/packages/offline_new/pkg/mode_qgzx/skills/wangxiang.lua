
local wangxiang = fk.CreateSkill {
  name = "ofl_qg__wangxiang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["ofl_qg__wangxiang"] = "望乡",
  [":ofl_qg__wangxiang"] = "锁定技，当你死亡时，你令所有其他角色弃置其装备区内的所有牌。",

  ["$ofl_qg__wangxiang"] = "还是别望他乡了。",
}

wangxiang:addEffect(fk.Death, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wangxiang.name, false, true)
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getOtherPlayers(player) })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      p:throwAllCards("e", wangxiang.name)
    end
  end
})

return wangxiang
