local guose = fk.CreateSkill {
  name = "huamao__guose",
  dynamic_desc = function (self, player, lang)
    if player:getTableMark("huamao_suit")[self.name] then
      return self.name.."_inner:"..player:getTableMark("huamao_suit")[self.name]
    end
  end,
}

Fk:loadTranslationTable{
  ["huamao__guose"] = "国色",
  [":huamao__guose"] = "你可以将一张<font color='red'>♦</font>牌当【乐不思蜀】使用。",

  [":huamao__guose_inner"] = "你可以将一张{1}牌当【乐不思蜀】使用。",

  ["#huamao__guose"] = "国色：将一张%arg牌当【乐不思蜀】使用",
}

local U = require "packages.utility.utility"

guose:addEffect("viewas", {
  anim_type = "control",
  pattern = "indulgence",
  prompt = function (self, player)
    return "#huamao__guose:::"..(player:getTableMark("huamao_suit")[guose.name] or "log_diamond")
  end,
  handly_pile = true,
  filter_pattern = function (self, player, card_name, selected)
    return {
      min_num = 1,
      max_num = 1,
      pattern = ".|.|"..U.ConvertSuit(player:getTableMark("huamao_suit")[guose.name] or "log_diamond", "sym", "str"),
    }
  end,
  view_as = function(self, player, cards)
    if #cards ~= 1 then return end
    local c = Fk:cloneCard("indulgence")
    c.skillName = guose.name
    c:addSubcard(cards[1])
    return c
  end,
  enabled_at_response = function (self, player, response)
    return not response
  end,
})

return guose
