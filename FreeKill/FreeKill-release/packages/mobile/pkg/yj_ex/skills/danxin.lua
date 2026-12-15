local danxin = fk.CreateSkill {
  name = "m_ex__danxin",
}

Fk:loadTranslationTable{
  ["m_ex__danxin"] = "殚心",
  [":m_ex__danxin"] = "你受到伤害后，或有角色因〖矫诏〗使用牌后，你摸一张牌，并可以令一名角色将其“矫诏”牌当【无中生有】使用。",

  ["#m_ex__danxin-choose"] = "殚心：你可以令一名角色将其“矫诏”牌当【无中生有】使用",

  ["$m_ex__danxin1"] = "河山万里，尽系哀家一人。",
  ["$m_ex__danxin2"] = "汝等贵为国栋，岂欲弄权掌君乎？",
}

---@param player Player
---@return integer?
local getJiaoZhao = function(player)
  return table.find(player:getCardIds("h"), function(id)
    return Fk:getCardById(id, true):getMark("@@m_ex__jiaozhao-inhand") ~= 0
  end)
end

local spec = {
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, danxin.name)
    if player.dead then return end
    local targets = table.filter(room:getAlivePlayers(false), function(p)
      return getJiaoZhao(p) ~= nil
    end)
    if #targets == 0 then return end
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = danxin.name,
      prompt = "#m_ex__danxin-choose",
      cancelable = true,
    })
    if #to > 0 then
      to = to[1]
      local id = getJiaoZhao(to)
      if id and to:canUse(Fk:cloneCard("ex_nihilo", nil, nil, danxin.name, id)) then
        room:useVirtualCard("ex_nihilo", { id }, to, to, danxin.name)
      end
    end
  end,
}

danxin:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

danxin:addEffect(fk.CardUseFinished, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(danxin.name) and
      table.contains(data.card.skillNames, "m_ex__jiaozhao")
  end,
  on_cost = Util.TrueFunc,
  on_use = spec.on_use,
})

return danxin
