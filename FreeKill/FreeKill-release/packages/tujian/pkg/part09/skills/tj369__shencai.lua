-- General: 神张飞 (tj369__shenzhangfei) / Skill: 神裁
-- adapted from tenyear/pkg/tenyear_sp/skills/shencai.lua
local shencai = fk.CreateSkill {
  name = "tj369__shencai",
}

Fk:loadTranslationTable{
  ["tj369__shencai"] = "神裁",
  [":tj369__shencai"] = "出牌阶段限一次，你可以令一名其他角色判定且你获得判定牌，若结果的牌面信息包含以下内容，其移去以下四种标记并获得对应标记： 体力—“笞”，受到伤害后失去等量体力； 武器—“杖”，不能响应【杀】； 打出—“徒”，不以此法失去手牌后随机弃置一张手牌； 距离—“流”，结束阶段翻面； 否则其获得1枚“死”，然后你获得其区域内一张牌。有“死”的角色：手牌上限减少“死”数；回合结束时，若其“死”数大于场上角色数，其死亡。",

  ["#tj369__shencai"] = "神裁：令一名角色进行判定",
  ["@@tj369__shencai_chi"] = "笞",
  ["@@tj369__shencai_zhang"] = "杖",
  ["@@tj369__shencai_tu"] = "徒",
  ["@@tj369__shencai_liu"] = "流",
  ["@tj369__shencai_si"] = "死",

}

shencai:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj369__shencai",
  card_num = 0,
  target_num = 1,
  times = function(self, player)
    return player.phase == Player.Play and 1 + player:getMark("tj369__xunshi") - player:usedEffectTimes(shencai.name, Player.HistoryPhase) or -1
  end,
  can_use = function(self, player)
    return player:usedEffectTimes(shencai.name, Player.HistoryPhase) < 1 + player:getMark("tj369__xunshi")
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local data = {
      who = target,
      reason = shencai.name,
      pattern = ".",
      extra_data = {
        shencaiSource = player,
      }
    }
    room:judge(data)
    if target.dead or data.card == nil then return end
    local result = {}
    if string.find(Fk:translate(":"..data.card.name, "zh_CN"), "体力") then
      table.insert(result, "@@tj369__shencai_chi")
    end
    if string.find(Fk:translate(":"..data.card.name, "zh_CN"), "武器") then
      table.insert(result, "@@tj369__shencai_zhang")
    end
    if string.find(Fk:translate(":"..data.card.name, "zh_CN"), "打出") then
      table.insert(result, "@@tj369__shencai_tu")
    end
    if string.find(Fk:translate(":"..data.card.name, "zh_CN"), "距离") then
      table.insert(result, "@@tj369__shencai_liu")
    end
    if #result == 0 then
      table.insert(result, "@tj369__shencai_si")
    end
    if result[1] ~= "@tj369__shencai_si" then
      for _, mark in ipairs({"@@tj369__shencai_chi", "@@tj369__shencai_zhang", "@@tj369__shencai_tu", "@@tj369__shencai_liu"}) do
        room:setPlayerMark(target, mark, 0)
      end
    end
    for _, mark in ipairs(result) do
      room:addPlayerMark(target, mark, 1)
      if mark == "@tj369__shencai_si" and not target:isNude() and not player.dead and not target.dead then
        local card = room:askToChooseCard(player, {
          target = target,
          flag = "hej",
          skill_name = shencai.name,
        })
        room:obtainCard(player, card, false, fk.ReasonPrey, player, shencai.name)
      end
    end
  end,
})

shencai:addEffect(fk.FinishJudge, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return data.extra_data and data.extra_data.shencaiSource == player and
      player.room:getCardArea(data.card) == Card.Processing and not player.dead
  end,
  on_use = function (self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove)
  end,
})

shencai:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, "tj369__xunshi", 0)
end)

shencai:addEffect(fk.Damaged, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@@tj369__shencai_chi") > 0 and not player.dead
  end,
  on_use = function (self, event, target, player, data)
    player.room:loseHp(player, data.damage, shencai.name)
  end,
})

shencai:addEffect(fk.TargetConfirmed, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and player:getMark("@@tj369__shencai_zhang") > 0 and not player.dead
  end,
  on_use = function (self, event, target, player, data)
    data:setDisresponsive(player)
  end,
})

shencai:addEffect(fk.AfterCardsMove, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    if player:getMark("@@tj369__shencai_tu") > 0 and not player:isKongcheng() and not player.dead then
      for _, move in ipairs(data) do
        if move.skillName ~= shencai.name and move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local cards = table.filter(player:getCardIds("h"), function (id)
      return not player:prohibitDiscard(id)
    end)
    if #cards > 0 then
      room:throwCard(room:tableRandomPick(cards), shencai.name, player, player)
    end
  end,
})

shencai:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@@tj369__shencai_liu") > 0 and player.phase == Player.Finish and not player.dead
  end,
  on_use = function (self, event, target, player, data)
    player:turnOver()
  end,
})

shencai:addEffect(fk.TurnEnd, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("@tj369__shencai_si") > #player.room.alive_players and not player.dead
  end,
  on_use = function (self, event, target, player, data)
    player.room:killPlayer({who = player})
  end,
})

shencai:addEffect("maxcards", {
  correct_func = function(self, player)
    return -player:getMark("@tj369__shencai_si")
  end,
})

-- AI: every outcome hurts the target and I get the judge card -> judge an enemy,
-- preferring the one with the most "死" (closest to dying from it), then the one with fewer hp
shencai:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 7,
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local best, best_v = nil, -100000
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then
        local v = p:getMark("@tj369__shencai_si") * 10 - p.hp
        if v > best_v then best, best_v = p, v end
      end
    end
    if best then return { {}, { best } }, 150 end
  end,
})

return shencai
