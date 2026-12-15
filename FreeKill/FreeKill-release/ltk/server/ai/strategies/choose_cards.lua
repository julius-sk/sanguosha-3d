local AIStrategy = require "ltk.server.ai.strategy"

---@class AI.ChooseCardsStrategy : AIStrategy
local ChooseCardsStrategy = AIStrategy:subclass("AI.ChooseCardsStrategy")

---@param ai SmartAI
---@return integer[]?, number?
function ChooseCardsStrategy:think(ai)
end

---@param val integer[]?
---@return integer[]?
function ChooseCardsStrategy:convertThinkResult(val)
  if not val then return end
  return val
end

-- tujian patch: 挂在技能骨架上时，room:askToChooseCards（AskForCardsChosen）会按 skill_name 找到它，
-- 见 SmartAI:tjChooseCardsBySkill。choose_cards 是 think 的别名。
---@param spec {
---  think?: (fun(self: AI.ChooseCardsStrategy, ai: SmartAI): integer[]?, number?),
---  choose_cards?: (fun(self: AI.ChooseCardsStrategy, ai: SmartAI): integer[]?, number?),
---}
---@return AI.ChooseCardsStrategy
local function newChooseCardsStrategy(spec)
  local ret = ChooseCardsStrategy:new()
  if spec.think then
    ret.think = spec.think
  elseif spec.choose_cards then -- tujian patch
    ret.think = spec.choose_cards
  end

  return ret
end

return {
  ChooseCardsStrategy,
  newChooseCardsStrategy,
}

