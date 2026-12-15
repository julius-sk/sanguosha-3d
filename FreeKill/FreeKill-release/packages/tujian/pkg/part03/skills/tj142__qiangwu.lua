-- General: tj142__zhangxingcai (张星彩)  Skill: 枪舞
-- adapted from sp/pkg/sp/skills/qiangwu.lua

local qiangwu = fk.CreateSkill {
  name = "tj142__qiangwu",
}

Fk:loadTranslationTable{
  ["tj142__qiangwu"] = "枪舞",
  [":tj142__qiangwu"] = "出牌阶段限一次，你可以进行判定并获得判定牌，然后你选择一项，直到回合结束：1. 你使用点数小于等于判定结果的【杀】无距离及次数限制；2. 使用点数大于等于判定结果的【杀】无距离及次数限制。",

  ["#tj142__qiangwu"] = "枪舞：进行判定并获得判定牌，然后选择本回合点数不大于或不小于判定结果的【杀】无距离和次数限制",
  ["#tj142__qiangwu-choice"] = "枪舞：判定结果为%arg，请选择一项",
  ["tj142__qiangwu_le"] = "点数小于等于判定结果的【杀】无距离及次数限制",
  ["tj142__qiangwu_ge"] = "点数大于等于判定结果的【杀】无距离及次数限制",
  ["@tj142__qiangwu-turn"] = "枪舞",
}

---@param player Player
---@param card Card
local function matchQiangwu(player, card)
  local number = player:getMark("tj142__qiangwu_num-turn")
  local mode = player:getMark("tj142__qiangwu_mode-turn")
  if number == 0 or mode == 0 or not card or card.trueName ~= "slash" then return false end
  if mode == 1 then
    return card.number <= number
  else
    return card.number >= number
  end
end

qiangwu:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj142__qiangwu",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(qiangwu.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local judge = {
      who = player,
      reason = qiangwu.name,
      pattern = ".",
    }
    room:judge(judge)
    if player.dead or not judge.card then return end
    local number = judge.card.number
    if room:getCardArea(judge.card) == Card.DiscardPile then
      room:obtainCard(player, judge.card, true, fk.ReasonJustMove, player, qiangwu.name)
    end
    if player.dead then return end
    local choice = room:askToChoice(player, {
      choices = { "tj142__qiangwu_le", "tj142__qiangwu_ge" },
      skill_name = qiangwu.name,
      prompt = "#tj142__qiangwu-choice:::" .. number,
    })
    room:setPlayerMark(player, "tj142__qiangwu_num-turn", number)
    room:setPlayerMark(player, "tj142__qiangwu_mode-turn", choice == "tj142__qiangwu_ge" and 2 or 1)
    room:setPlayerMark(player, "@tj142__qiangwu-turn", (choice == "tj142__qiangwu_ge" and "≥" or "≤") .. number)
  end,
})

qiangwu:addEffect(fk.PreCardUse, {
  can_refresh = function(self, event, target, player, data)
    return target == player and matchQiangwu(player, data.card)
  end,
  on_refresh = function(self, event, target, player, data)
    data.extraUse = true
  end,
})

qiangwu:addEffect("targetmod", {
  bypass_times = function(self, player, skill, scope, card)
    return card and matchQiangwu(player, card)
  end,
  bypass_distances = function(self, player, skill, card)
    return card and matchQiangwu(player, card)
  end,
})

-- AI：白拿判定牌，总是发动；有【杀】时抢在出杀前发动。
qiangwu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    local has_slash = table.find(ai.player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    return { {}, {} }, has_slash and 250 or 50
  end,
})
-- 选让手里更多【杀】受益的一项；一样多时，判定点数大选“≤”，小选“≥”。
qiangwu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local n = tonumber((ai.data[6] or ""):match(":::(%d+)") or "") or 7
    local le, ge = 0, 0
    for _, id in ipairs(ai.player:getCardIds("h")) do
      local c = Fk:getCardById(id)
      if c.trueName == "slash" then
        if c.number <= n then le = le + 1 end
        if c.number >= n then ge = ge + 1 end
      end
    end
    if le > ge or (le == ge and n >= 7) then return { "tj142__qiangwu_le" }, 1 end
    return { "tj142__qiangwu_ge" }, 1
  end,
})

return qiangwu
