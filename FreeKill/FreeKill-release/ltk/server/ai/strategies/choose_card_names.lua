-- tujian patch: 整个文件。U.askForChooseCardNames 走 askToCustomDialog（ChooseCardNamesBox.qml），
-- 以前电脑一律取消（不可取消时引擎随机）。挂在发起技能骨架上后，SmartAI:handleCustomDialog 按 skill_name 找到它。
-- ai.data = { component = { url, model = { prop = { choices, minNum, maxNum, prompt, allChoices,
--   cancelable, repeatable } } }, skill_name }
-- choose_names(self, ai) 返回 牌名数组, 收益；返回 {} = 不选（可取消时即取消）；nil 或不合法 = 照旧（取消）。
local AIStrategy = require "ltk.server.ai.strategy"

---@class AI.ChooseCardNamesStrategy : AIStrategy
local ChooseCardNamesStrategy = AIStrategy:subclass("AI.ChooseCardNamesStrategy")

---@param ai SmartAI
---@return string[]?, number?
function ChooseCardNamesStrategy:think(ai)
end

---@param spec {
---  think?: (fun(self: AI.ChooseCardNamesStrategy, ai: SmartAI): string[]?, number?),
---  choose_names?: (fun(self: AI.ChooseCardNamesStrategy, ai: SmartAI): string[]?, number?),
---}
---@return AI.ChooseCardNamesStrategy
local function newChooseCardNamesStrategy(spec)
  local ret = ChooseCardNamesStrategy:new()
  if spec.think then
    ret.think = spec.think
  elseif spec.choose_names then
    ret.think = spec.choose_names
  end
  return ret
end

return {
  ChooseCardNamesStrategy,
  newChooseCardNamesStrategy,
}
