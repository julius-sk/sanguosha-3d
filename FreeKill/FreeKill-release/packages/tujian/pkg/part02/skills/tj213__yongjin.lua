-- General: 谋凌统 (tj213__moulingtong) / Skill: 勇进 (tj213__yongjin)
-- adapted from tenyear/pkg/tenyear_ex/skills/yongjin.lua (FreeKill community package, GPL-3.0)
local yongjin = fk.CreateSkill {
  name = "tj213__yongjin",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj213__yongjin"] = "勇进",
  [":tj213__yongjin"] = "限定技，出牌阶段，你可以移动场上至多三张装备牌，若移动的是其他角色的牌，你可以视为对其使用一张【杀】。当你脱离濒死后，此技能视为未发动过。",

  ["#tj213__yongjin"] = "勇进：依次移动三张装备！",
  ["#tj213__yongjin-choose"] = "勇进：你可以移动场上的一张装备牌",
  ["#tj213__yongjin-slash"] = "勇进：是否视为对 %dest 使用一张【杀】？",

}

yongjin:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj213__yongjin",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  can_use = function(self, player)
    return player:usedSkillTimes(yongjin.name, Player.HistoryGame) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local excludeIds = {}
    for _ = 1, 3 do
      if #room:canMoveCardInBoard("e", nil, excludeIds) == 0 or player.dead then break end
      local tos = room:askToChooseToMoveCardInBoard(player, {
        skill_name = yongjin.name,
        flag = "e",
        prompt = "#tj213__yongjin-choose",
        cancelable = true,
        no_indicate = false,
        exclude_ids = excludeIds,
      })
      if #tos == 2 then
        local result = room:askToMoveCardInBoard(player, {
          target_one = tos[1],
          target_two = tos[2],
          skill_name = yongjin.name,
          flag = "e",
          exclude_ids = excludeIds,
        })
        if result then
          table.insert(excludeIds, result.card.id)
          local from = result.from
          if from ~= player and not player.dead and not from.dead then
            local slash = Fk:cloneCard("slash")
            slash.skillName = yongjin.name
            if player:canUseTo(slash, from, { bypass_times = true, bypass_distances = true }) and
              room:askToSkillInvoke(player, {
                skill_name = yongjin.name,
                prompt = "#tj213__yongjin-slash::"..from.id,
              }) then
              room:useVirtualCard("slash", nil, player, from, yongjin.name, true)
            end
          end
        else
          break
        end
      else
        break
      end
    end
  end,
})

-- after you leave the dying state, the skill is refreshed
yongjin:addEffect(fk.AfterDying, {
  can_refresh = function(self, event, target, player, data)
    return target == player and not player.dead and player:hasSkill(yongjin.name, true) and
      player:usedSkillTimes(yongjin.name, Player.HistoryGame) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    player:setSkillUseHistory(yongjin.name, 0, Player.HistoryGame)
  end,
})

-- AI：只做“敌人装备 → 己方空栏”的移动（且这对角色之间没有能反向移动的牌，避免引擎随机挑到己方的牌）；
-- 能移动时出牌阶段发动；从敌人处移牌后视为对其出杀。
local function yongjinPlan(ai, exclude)
  for _, a in ipairs(ai.room.alive_players) do
    if ai:isEnemy(a) then
      for _, b in ipairs(ai.room.alive_players) do
        if ai:isFriend(b) and a:canMoveCardsInBoardTo(b, "e", exclude) and
          not b:canMoveCardsInBoardTo(a, "e", exclude) then
          return { a, b }
        end
      end
    end
  end
end
yongjin:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] == "choose_players_to_move_card_in_board" then
      local plan = yongjinPlan(ai, (ai.data[4] or {}).excludeIds or {})
      if plan then return { {}, plan }, 1 end
      return nil
    end
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if yongjinPlan(ai, {}) then return { {}, {} }, 50 end
  end,
})
yongjin:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not prompt then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return yongjin
