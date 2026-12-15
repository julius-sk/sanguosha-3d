-- General: 界贾诩 (tj279__jiejiaxu)
-- Skill: 乱武 (tj279__luanwu)
-- adapted from ol/pkg/ol_ex/skills/luanwu.lua (GPL-3.0)
local luanwu = fk.CreateSkill {
  name = "tj279__luanwu",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["tj279__luanwu"] = "乱武",
  [":tj279__luanwu"] = "限定技，出牌阶段，你可以令所有其他角色依次对距离最近的另一名角色使用【杀】，否则失去1点体力。所有角色结算完毕后，你视为使用一张无距离限制的【杀】。此技能发动结算完后，你可回满体力然后变换国籍为魏。",

  ["#tj279__luanwu"] = "乱武：令所有其他角色选择：对距离最近的角色出杀，或失去1点体力",
  ["#tj279__luanwu-use"] = "乱武：对距离最近的一名角色使用一张【杀】，否则失去1点体力",
  ["#tj279__luanwu-slash"] = "乱武：你可以视为使用一张无距离限制的【杀】",
  ["#tj279__luanwu-wei"] = "乱武：是否回满体力，然后将势力变更为魏？",
}

luanwu:addEffect("active", {
  prompt = "#tj279__luanwu",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(luanwu.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    room:doIndicate(player, room:getOtherPlayers(player, false))
    for _, target in ipairs(room:getOtherPlayers(player)) do
      if not target.dead then
        local other_players = table.filter(room:getOtherPlayers(target, false), function(p)
          return not p:isRemoved()
        end)
        local luanwu_targets = table.filter(other_players, function(p2)
          return table.every(other_players, function(p1)
            return target:distanceTo(p1) >= target:distanceTo(p2)
          end)
        end)
        local use = room:askToUseCard(target, {
          skill_name = luanwu.name,
          pattern = "slash",
          prompt = "#tj279__luanwu-use",
          cancelable = true,
          extra_data = {
            exclusive_targets = table.map(luanwu_targets, Util.IdMapper),
            bypass_times = true,
          }
        })
        if use then
          use.extraUse = true
          room:useCard(use)
        else
          room:loseHp(target, 1, luanwu.name)
        end
      end
    end
    if player.dead then return end
    room:askToUseVirtualCard(player, {
      name = "slash",
      skill_name = luanwu.name,
      prompt = "#tj279__luanwu-slash",
      extra_data = {
        bypass_distances = true,
        bypass_times = true,
        extraUse = true,
      }
    })
    if player.dead then return end
    if room:askToSkillInvoke(player, {
      skill_name = luanwu.name,
      prompt = "#tj279__luanwu-wei",
    }) then
      if player:isWounded() then
        room:recover{
          who = player,
          num = player.maxHp - player.hp,
          recoverBy = player,
          skillName = luanwu.name,
        }
      end
      if not player.dead and player.kingdom ~= "wei" then
        room:changeKingdom(player, "wei", true)
      end
    end
  end,
})


-- AI：敌人（濒死边缘的算双倍）比队友多至少两个才发动；结算末尾的视为【杀】挑收益最高的目标；
-- 回满体力并变魏：受伤就答应。
luanwu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      if ai.data[1] ~= "virtual_viewas" then
        local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
        if aux then return aux:think(ai) end
        return nil
      end
      local card = Fk:cloneCard("slash")
      card.skillName = self.skill_name
      local best, best_val = nil, 0
      for _, p in ipairs(ai:getEnabledTargets()) do
        local v = ai:getBenefitOfEvents(function(logic)
          logic:useCard { from = ai.player, tos = { p }, card = card }
        end)
        if v > best_val then best, best_val = p, v end
      end
      if best then return { {}, { best } }, best_val end
      return nil
    end
    local score = 0
    for _, p in ipairs(ai.room:getOtherPlayers(ai.player, false)) do
      local w = p.hp <= 1 and 2 or 1
      if ai:isEnemy(p) then score = score + w elseif ai:isFriend(p) then score = score - w end
    end
    if score >= 2 then return { {}, {} }, 100 * score end
  end,
})
luanwu:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai) return ai.player:isWounded() end,
})

return luanwu