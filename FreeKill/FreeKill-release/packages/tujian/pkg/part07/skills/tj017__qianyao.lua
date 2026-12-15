-- General: 界邓艾 (tj017__jiedengai) / Skill: 潜曜 (tj017__qianyao)
-- 图鉴原创；蓄谋（premeditate）用 utility 包现成的实现
local X = require "packages.tujian.pkg.part07.xumou_util"

local qianyao = fk.CreateSkill{
  name = "tj017__qianyao",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj017__qianyao"] = "潜曜",
  [":tj017__qianyao"] = "锁定技，你造成或受到2次伤害后，你摸你的蓄谋牌数量的牌（至少为1，至多为3）。你回合内使用牌时，如果牌名与你本回合使用过的蓄谋牌相同时，此牌无法被响应。",

  ["@tj017__qianyao"] = "潜曜",
}

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianyao.name)
  end,
  on_cost = Util.TrueFunc,
  on_trigger = function(self, event, target, player, data)
    local room = player.room
    -- 造成与受到合并计数，每满两次摸一次牌
    if player:getMark("@tj017__qianyao") == 0 then
      room:setPlayerMark(player, "@tj017__qianyao", 1)
    else
      room:setPlayerMark(player, "@tj017__qianyao", 0)
      self:doCost(event, target, player, data)
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(math.max(1, math.min(3, #X.cards(player))), qianyao.name)
  end,
}
qianyao:addEffect(fk.Damage, spec)
qianyao:addEffect(fk.Damaged, spec)

qianyao:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianyao.name) and player.room.current == player and
      not (data.extra_data and data.extra_data.premeditate) and
      table.contains(player:getTableMark("tj017__qianyao_names-turn"), data.card.trueName)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    data:setDisresponsive()
  end,

  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(qianyao.name, true) and data.extra_data and data.extra_data.premeditate
  end,
  on_refresh = function(self, event, target, player, data)
    player.room:addTableMarkIfNeed(player, "tj017__qianyao_names-turn", data.card.trueName)
  end,
})

return qianyao
