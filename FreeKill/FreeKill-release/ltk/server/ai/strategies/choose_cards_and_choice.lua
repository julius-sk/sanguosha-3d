local AIStrategy = require "ltk.server.ai.strategy"

---@class AI.ChooseCardsAndChoiceStrategy : AIStrategy
local ChooseCardsAndChoiceStrategy = AIStrategy:subclass("AI.ChooseCardsAndChoiceStrategy")

---@param ai SmartAI
---@return integer[]?, number?
function ChooseCardsAndChoiceStrategy:chooseCards(ai)
end

---@param ai SmartAI
---@return string?, number?
function ChooseCardsAndChoiceStrategy:chooseChoice(ai)
end

-- tujian patch: room:askToChooseCardsAndChoice（AskForCardsAndChoice）按 skill_name 找到它，见
-- SmartAI:handleAskForCardsAndChoice。可写 think(self, ai) 返回 { cards = ids, choice = 选项 }, 收益；
-- 或分开写 choose_cards(self, ai) -> ids 与 choose_choice(self, ai, cards) -> 选项。
---@param spec {
---  think?: (fun(self: AI.ChooseCardsAndChoiceStrategy, ai: SmartAI): table?, number?),
---  choose_cards?: (fun(self: AI.ChooseCardsAndChoiceStrategy, ai: SmartAI): integer[]?, number?),
---  choose_choice?: (fun(self: AI.ChooseCardsAndChoiceStrategy, ai: SmartAI): string?, number?),
---}
---@return AI.ChooseCardsAndChoiceStrategy
local function newChooseCardsAndChoiceStrategy(spec)
  local ret = ChooseCardsAndChoiceStrategy:new()
  if spec.think then ret.think = spec.think end -- tujian patch
  if spec.choose_cards then
    ret.chooseCards = spec.choose_cards
  end
  if spec.choose_choice then
    ret.chooseChoice = spec.choose_choice
  end

  return ret
end

return {
  ChooseCardsAndChoiceStrategy,
  newChooseCardsAndChoiceStrategy,
}

