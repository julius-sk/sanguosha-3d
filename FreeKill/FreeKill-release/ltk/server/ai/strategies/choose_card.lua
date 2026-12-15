local AIStrategy = require "ltk.server.ai.strategy"

---@class AI.ChooseCardStrategy : AIStrategy
local ChooseCardStrategy = AIStrategy:subclass("AI.ChooseCardStrategy")

---@return integer?, number?
function ChooseCardStrategy:think(ai)
end

---@param val integer?
---@return integer?
function ChooseCardStrategy:convertThinkResult(val)
  if not val then return end
  return val
end



-- tujian patch: 挂在技能骨架上时，room:askToChooseCard（AskForCardChosen）会按 skill_name 找到它，
-- 见 SmartAI:handleAskForCardChosen。choose_card 是 think 的别名，返回 牌id, 收益。
---@param spec {
--- think?: fun(self: AI.ChooseCardStrategy, ai: SmartAI),
--- choose_card?: fun(self: AI.ChooseCardStrategy, ai: SmartAI),
--- }
---@return AI.ChooseCardStrategy
local function newChooseCardStrategy(spec)
  local ret = ChooseCardStrategy:new()

  if spec.think then ret.think = spec.think
  elseif spec.choose_card then ret.think = spec.choose_card end -- tujian patch

  return ret
end

return {
  ChooseCardStrategy,
  newChooseCardStrategy,
}

