
local wushuang = fk.CreateSkill {
  name = "wzzz__wushuang",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["wzzz__wushuang"] = "无双",
  [":wzzz__wushuang"] = "锁定技，你使用的【杀】需两张【闪】才能抵消；与你进行【决斗】的角色每次响应需打出两张【杀】。"..
  "你使用的非虚拟【决斗】可以选择至多三名角色为目标。",

  ["#wzzz__wushuang-choose"] = "无双：你可以为此%arg额外指定至多%arg2个目标",

  ["$wzzz__wushuang1"] = "画戟一击，五脏俱损！",
  ["$wzzz__wushuang2"] = "尔等凡夫，怎敌吾千钧之力！",
}

local spec = {
  on_use = function(self, event, target, player, data)
    local to = (event == fk.TargetConfirmed and data.card.trueName == "duel") and data.from or data.to
    data:setResponseTimes(2, to)
  end,
}

wushuang:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wushuang.name) and
      table.contains({ "slash", "duel" }, data.card.trueName)
  end,
  on_use = spec.on_use,
})
wushuang:addEffect(fk.TargetConfirmed, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wushuang.name) and data.card.trueName == "duel"
  end,
  on_use = spec.on_use,
})

wushuang:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(wushuang.name) and
      data.card.trueName == "duel" and #Card:getIdList(data.card) > 0 and
      #data:getExtraTargets() > 0 and #data.tos < 3
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 3 - #data.tos
    local tos = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = n,
      targets = data:getExtraTargets(),
      skill_name = wushuang.name,
      prompt = "#wzzz__wushuang-choose:::"..data.card:toLogString()..":"..n,
      cancelable = true,
    })
    if #tos > 0 then
      for _, p in ipairs(tos) do
        data:addTarget(p)
      end
    end
  end,
})

return wushuang
