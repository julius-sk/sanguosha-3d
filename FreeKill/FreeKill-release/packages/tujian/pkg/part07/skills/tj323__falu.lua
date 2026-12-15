-- General: 张琪瑛 (tj323__zhangqiying) / Skill: 法箓 (tj323__falu)
-- adapted from tenyear/pkg/tenyear_sp/skills/falu.lua (FreeKill community package, GPL-3.0)
local tj323__falu = fk.CreateSkill {
  name = "tj323__falu",
}

Fk:loadTranslationTable{
  ["tj323__falu"] = "法箓",
  [":tj323__falu"] = "当你失去一张手牌时，记录此牌花色（只记录最近三次）。当记录的三个花色相同时，你移除记录花色并从牌堆中获得其他三种花色的牌各一张；当记录的三个花色各不相同时，你移除记录花色并可以令一名角色失去或回复1点体力。",

  ["@tj323__falu"] = "法箓",
  ["#tj323__falu-choose"] = "法箓：选择一名角色，令其失去或回复1点体力",
  ["tj323__falu_losehp"] = "令%dest失去1点体力",
  ["tj323__falu_recover"] = "令%dest回复1点体力",

}

tj323__falu:addEffect(fk.AfterCardsMove, {
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj323__falu.name) then
      for _, move in ipairs(data) do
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
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local skillName = tj323__falu.name
    local mark = player:getTableMark("@tj323__falu")
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerHand then
            table.insert(mark, Fk:getCardById(info.cardId, true):getSuitString(true))
          end
        end
      end
    end
    if #mark > 2 then
      mark = { mark[#mark-2], mark[#mark-1], mark[#mark] }
      room:setPlayerMark(player, "@tj323__falu", mark)

      if mark[1] == mark[2] and mark[2] == mark[3] then
        room:setPlayerMark(player, "@tj323__falu", 0)
        if player:hasSkill("tj323__zhenyi") then
          room:addTableMarkIfNeed(player, "@tj323__zhenyi", mark[1])
        end

        --实测从牌堆底开始检索，背面移动
        local suits = {"spade", "club", "heart", "diamond"}
        table.removeOne(suits, string.sub(mark[1], 5))
        local cards = {}
        local id = -1
        for i = #room.draw_pile, 1, -1 do
          id = room.draw_pile[i]
          if table.removeOne(suits, Fk:getCardById(id):getSuitString()) then
            table.insert(cards, id)
            if #suits == 0 then break end
          end
        end
        if #cards > 0 then
          room:obtainCard(player, cards, false, fk.ReasonJustMove, player, skillName)
        end

      elseif mark[1] ~= mark[2] and mark[2] ~= mark[3] and mark[1] ~= mark[3] then
        room:setPlayerMark(player, "@tj323__falu", 0)
        if player:hasSkill("tj323__zhenyi") and player:hasSkill("tj323__dianhua", true) and player:getMark("tj323__dianhua") < 4 then
          room:addPlayerMark(player, "tj323__dianhua")
        end
        local tos = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = room.alive_players,
          skill_name = skillName,
          prompt = "#tj323__falu-choose",
          cancelable = true,
        })
        if #tos > 0 then
          local choice = room:askToChoice(player, {
            choices = {"tj323__falu_losehp::" .. tos[1].id, "tj323__falu_recover::" .. tos[1].id},
            skill_name = skillName
          })
          if choice:startsWith("tj323__falu_losehp") then
            room:loseHp(tos[1], 1, skillName)
          elseif tos[1]:isWounded() then
            room:recover({
              who = tos[1],
              num = 1,
              recoverBy = player,
              skillName = skillName,
            })
          end
        end
      end
    else
      room:setPlayerMark(player, "@tj323__falu", mark)
    end
  end,
})

tj323__falu:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "@tj323__falu", 0)
end)

-- AI：四色齐时，比较「令敌人失去1点体力」与「令受伤队友回复1点体力」，选收益最高者；选项按目标敌友决定
tj323__falu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local v = ai:getBenefitOfEvents(function(logic)
        logic:loseHp(p, 1, self.skill_name)
      end)
      if p:isWounded() then
        v = math.max(v, ai:getBenefitOfEvents(function(logic)
          logic:recover { who = p, num = 1, recoverBy = ai.player, skillName = self.skill_name }
        end))
      end
      if v > best_val then best, best_val = p, v end
    end
    if best then return { best }, best_val end
    return {}, 0
  end,
})
tj323__falu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber(choices[1]:split(":")[3]) or 0)
    local want = (to and ai:isFriend(to)) and "tj323__falu_recover" or "tj323__falu_losehp"
    for _, c in ipairs(choices) do
      if c:startsWith(want) then return { c }, 1 end
    end
    return { choices[1] }, 0
  end,
})

return tj323__falu
