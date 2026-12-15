-- 蓄谋（premeditate）相关的小工具：蓄谋本身用 utility 包现成的 Utility.premeditate 与 #premeditate_rule&
local M = {}

--- 某角色判定区里的蓄谋牌 id
---@param player Player
---@return integer[]
function M.cards(player)
  return table.filter(player:getCardIds("j"), function(id)
    local card = player:getVirtualEquip(id)
    return card ~= nil and card.name == "premeditate"
  end)
end

--- 询问使用一张自己的蓄谋牌（写法同 utility/aux_skills/premeditate_rule.lua 判定阶段的处理）
---@param player ServerPlayer
---@param skill_name string
---@param prompt string
---@return UseCardData?
function M.askToUse(player, skill_name, prompt)
  local room = player.room
  local ids = M.cards(player)
  if #ids == 0 then return end
  local use = room:askToUseRealCard(player, {
    pattern = ids,
    skill_name = skill_name,
    prompt = prompt,
    expand_pile = ids,
    extra_data = {
      expand_pile = ids,
      extraUse = true,
      bypass_times = true,
    },
    cancelable = true,
    skip = true,
  })
  if use then
    use.extra_data = use.extra_data or {}
    use.extra_data.premeditate = true
    player:removeVirtualEquip(use.card.id)
    room:useCard(use)
    return use
  end
end

return M
