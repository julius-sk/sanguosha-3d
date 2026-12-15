local chonggou = fk.CreateSkill {
  name = "mrss__chonggou",
}

Fk:loadTranslationTable{
  ["mrss__chonggou"] = "重构",
  [":mrss__chonggou"] = "当装备数不小于你的角色使用一张牌时，你可以消耗1点能量令此牌无效，然后其视为使用任意张牌名字数之和"..
  "至多为X的基本牌或普通锦囊牌（X为此牌的牌名字数）。",

  ["#mrss__chonggou-invoke"] = "重构：你可以消耗1点能量令%arg无效，%dest 视为使用牌名字数之和为%arg2的牌",
  ["#mrss__chonggou-use"] = "重构：视为使用任意张基本牌或普通锦囊牌（剩余牌名字数：%arg）",
}

local U = require "packages.offline_new.ofl_util"

chonggou:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return player:hasSkill(chonggou.name) and player:getMark("@!mrss_energy") > 0 and
      #target:getCardIds("e") >= #player:getCardIds("e")
  end,
  on_cost = function (self, event, target, player, data)
    if player.room:askToSkillInvoke(player, {
      skill_name = chonggou.name,
      prompt = "#mrss__chonggou-invoke::"..target.id..":"..data.card:toLogString()..":"..data.card:getNameLength(),
    }) then
      event:setCostData(self, { tos = { target } } )
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    U.costEnergy(player, 1, "mrss")
    data:setNullified()
    local total = data.card:getNameLength()
    while not target.dead and total > 0 do
      local all_names = table.filter(Fk:getAllCardNames("bt"), function (name)
        return Fk:cloneCard(name):getNameLength() <= total
      end)
      local names = target:getViewAsCardNames(chonggou.name, all_names, nil, nil, { bypass_times = true })
      if #names < 1 then return end
      local use = room:askToUseVirtualCard(target, {
        name = all_names,
        skill_name = chonggou.name,
        prompt = "#mrss__chonggou-use:::"..total,
        cancelable = true,
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
      if use then
        total = total - use.card:getNameLength()
      else
        return
      end
    end
  end,
})

return chonggou
