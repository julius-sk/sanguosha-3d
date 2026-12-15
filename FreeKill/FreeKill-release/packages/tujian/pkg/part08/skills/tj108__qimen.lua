-- General: 界诸葛亮 (tj108__jiezhugeliang) / Skill: 奇门 (tj108__qimen)
-- adapted from freekill-core/standard_cards/pkg/skills/eight_diagram.lua (GPL-3.0)；黑色摸一张牌是图鉴版新增
local qimen = fk.CreateSkill {
  name = "tj108__qimen",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj108__qimen"] = "奇门",
  [":tj108__qimen"] = "锁定技，每当你需要使用或打出一张【闪】时，你选择是否进行一次判定：若判定结果为红色，则视为你使用或打出了一张【闪】；若判定结果为黑色，则你摸一张牌。",
}

---@type AskForCardFunc
local spec = function(self, event, target, player, data)
  local room = player.room
  local judgeData = {
    who = player,
    reason = qimen.name,
    pattern = ".|.|red",
  }
  room:judge(judgeData)
  if judgeData:matchPattern() then
    local new_card = Fk:cloneCard("jink")
    new_card.skillName = qimen.name
    local result = {
      from = player,
      card = new_card,
    }
    if event:isInstanceOf(fk.AskForCardUse) then
      result.tos = {}
    end
    data.result = result
    return true
  elseif judgeData.card and judgeData.card.color == Card.Black and not player.dead then
    player:drawCards(1, qimen.name)
  end
end

local function cost(self, event, target, player, data)
  return player.room:askToSkillInvoke(player, { skill_name = qimen.name })
end

qimen:addEffect(fk.AskForCardUse, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qimen.name) and
      Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none") and
      not player:prohibitUse(Fk:cloneCard("jink")) and
      (data.extraData == nil or data.extraData.not_passive ~= true)
  end,
  on_cost = cost,
  on_use = spec,
})

qimen:addEffect(fk.AskForCardResponse, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(qimen.name) and
      Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none") and
      not player:prohibitResponse(Fk:cloneCard("jink"))
  end,
  on_cost = cost,
  on_use = spec,
})

-- AI：判定没有代价，总是发动
qimen:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return qimen
