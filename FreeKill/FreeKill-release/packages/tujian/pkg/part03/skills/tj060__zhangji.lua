-- General: tj060__qinghegongzhu (清河公主)  Skill: 长姬
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhangji.lua

local zhangji = fk.CreateSkill {
  name = "tj060__zhangji",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj060__zhangji"] = "长姬",
  [":tj060__zhangji"] = "锁定技，当一张牌指定目标时，若此牌目标数大于1且你为目标之一，此牌优先对你生效，然后你摸其余目标数张牌。",
}

zhangji:addEffect(fk.BeforeCardUseEffect, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhangji.name) and #data.tos > 1 and
      table.contains(data.tos, player)
  end,
  on_use = function(self, event, target, player, data)
    local new_tos = {}
    for _, to in ipairs(data.tos) do
      if to == player then
        table.insert(new_tos, to)
      end
    end
    for _, to in ipairs(data.tos) do
      if to ~= player then
        table.insert(new_tos, to)
      end
    end
    data.tos = new_tos
    player:drawCards(#data.tos - 1, zhangji.name)
  end,
})

return zhangji
