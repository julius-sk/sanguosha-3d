-- General: 费祎 (tj116__feiyi) / Skill: 和衷 (tj116__hezhong)
-- adapted from ol/pkg/qifu/skills/hezhong.lua (FreeKill community package, GPL-3.0)
local tj116__hezhong = fk.CreateSkill{
  name = "tj116__hezhong",
  max_branches_use_time = {
    ["hezhong1"] = {
      [Player.HistoryTurn] = 1
    },
    ["hezhong2"] = {
      [Player.HistoryTurn] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["tj116__hezhong"] = "和衷",
  [":tj116__hezhong"] = "每回合各限一次，当你的手牌数变为1后，你可以展示此牌并摸一张牌，然后你于本回合使用的下一张点数大于/小于此牌点数的普通锦囊牌多结算一次。",

  ["#tj116__hezhong-choice"] = "和衷：令你本回合点数大于或小于%arg的普通锦囊多结算一次",
  ["hezhong1"] = "大于",
  ["hezhong2"] = "小于",
  ["@tj116__hezhong-turn"] = "和衷",

}

---@param player ServerPlayer
local updataHezhongMark = function (player)
  local room = player.room
  local mark = {}
  if player:getMark("hezhong1-turn") > 0 and player:getMark("hezhong1used-turn") == 0 then
    table.insert(mark, ">"..player:getMark("hezhong1-turn"))
  end
  if player:getMark("hezhong2-turn") > 0 and player:getMark("hezhong2used-turn") == 0 then
    table.insert(mark, "&lt;"..player:getMark("hezhong2-turn"))
  end
  room:setPlayerMark(player, "@tj116__hezhong-turn", #mark > 0 and table.concat(mark, ";") or 0)
end

tj116__hezhong:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj116__hezhong.name) and player:getHandcardNum() == 1 then
      for _, move in ipairs(data) do
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = Fk:getCardById(player:getCardIds("h")[1]).number
    player:showCards(player:getCardIds("h"))
    if player.dead then return end
    player:drawCards(1, tj116__hezhong.name)
    if player.dead then return end
    local choices = {}
    for i = 1, 2, 1 do
      local choice = "hezhong"..i
      if tj116__hezhong:withinBranchTimesLimit(player, choice) then
        table.insert(choices, choice)
      end
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj116__hezhong.name,
      prompt = "#tj116__hezhong-choice:::"..n,
      all_choices = {"hezhong1", "hezhong2"},
    })
    room:setPlayerMark(player, choice.."-turn", n)
    player:addSkillBranchUseHistory(tj116__hezhong.name, choice)
    updataHezhongMark(player)
  end,
}, { check_skill_limit = true })
tj116__hezhong:addEffect(fk.CardUsing, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and #data.tos > 0 and data.card:isCommonTrick() and data.card.number > 0 and
      ((player:getMark("hezhong1-turn") > 0 and
        player:getMark("hezhong1used-turn") == 0 and
        data.card.number > player:getMark("hezhong1-turn")) or
      (player:getMark("hezhong2-turn") > 0 and
        player:getMark("hezhong2used-turn") == 0 and
        data.card.number < player:getMark("hezhong2-turn")))
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 0
    if player:getMark("hezhong1-turn") > 0 and player:getMark("hezhong1used-turn") == 0 and
      data.card.number > player:getMark("hezhong1-turn") then
      n = n + 1
      room:setPlayerMark(player, "hezhong1used-turn", 1)
    end
    if player:getMark("hezhong2-turn") > 0 and player:getMark("hezhong2used-turn") == 0 and
      data.card.number < player:getMark("hezhong2-turn") then
      n = n + 1
      room:setPlayerMark(player, "hezhong2used-turn", 1)
    end
    updataHezhongMark(player)
    data.additionalEffect = (data.additionalEffect or 0) + n
  end,
})

-- AI: showing + drawing 1 is free
tj116__hezhong:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- AI: pick the side (greater / smaller than n) that more card numbers fall into
tj116__hezhong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local n = tonumber(ai.data[6]:split(":")[4]) or 7
    local want = (13 - n >= n - 1) and "hezhong1" or "hezhong2"
    if table.contains(choices, want) then return { want }, 1 end
    return { choices[1] }, 0
  end,
})

return tj116__hezhong
