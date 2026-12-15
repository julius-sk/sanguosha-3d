-- General: 界姜维 (tj109__jiejiangwei)
-- Skill: 叫阵 (tj109__jiaozhen)
-- original
local jiaozhen = fk.CreateSkill {
  name = "tj109__jiaozhen",
}

Fk:loadTranslationTable{
  ["tj109__jiaozhen"] = "叫阵",
  [":tj109__jiaozhen"] = "出牌阶段限一次，你可以令至多X名其他角色依次选择一项(X为你的当前体力值)：1.对你使用一张无距离限制的【杀】，若直到此【杀】结算结束时，你未发动“麒麟”，你获得其一张牌；2.令你获得其一张牌。",

  ["#tj109__jiaozhen"] = "叫阵：令至多%arg名其他角色选择：对你使用【杀】，或令你获得其一张牌",
  ["#tj109__jiaozhen-slash"] = "叫阵：对 %src 使用一张【杀】（无距离限制），否则其获得你一张牌",
}

jiaozhen:addEffect("active", {
  anim_type = "control",
  prompt = function (self, player)
    return "#tj109__jiaozhen:::" .. player.hp
  end,
  card_num = 0,
  min_target_num = 1,
  max_target_num = function (self, player)
    return player.hp
  end,
  can_use = function(self, player)
    return player.hp > 0 and player:usedSkillTimes(jiaozhen.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return to_select ~= player and #selected < player.hp
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local tos = table.simpleClone(effect.tos)
    room:sortByAction(tos)
    for _, p in ipairs(tos) do
      if player.dead then return end
      if not p.dead then
        local use = room:askToUseCard(p, {
          skill_name = jiaozhen.name,
          pattern = "slash",
          prompt = "#tj109__jiaozhen-slash:" .. player.id,
          cancelable = true,
          extra_data = {
            exclusive_targets = { player.id },
            bypass_distances = true,
            bypass_times = true,
          },
        })
        local get = true
        if use then
          use.extraUse = true
          local n = player:usedSkillTimes("tj109__qilin", Player.HistoryGame)
          room:useCard(use)
          get = player:usedSkillTimes("tj109__qilin", Player.HistoryGame) == n
        end
        if get and not player.dead and not p.dead and not p:isNude() then
          local id = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = jiaozhen.name,
          })
          if id then
            room:obtainCard(player, id, false, fk.ReasonPrey, player, jiaozhen.name)
          end
        end
      end
    end
  end,
})

-- AI：点有牌的敌人（牌多的优先）。每人可能对我出【杀】（麒麟把伤害改为失去体力），所以人数不超过体力值-1
jiaozhen:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    local n = ai.player.hp - 1
    if n < 1 then return end
    local enemies = table.filter(ai:getEnabledTargets(), function(p)
      return ai:isEnemy(p) and not p:isNude()
    end)
    if #enemies == 0 then return end
    table.sort(enemies, function(a, b) return #a:getCardIds("he") > #b:getCardIds("he") end)
    local tos = table.slice(enemies, 1, math.min(n, #enemies) + 1)
    return { {}, tos }, 60 * #tos
  end,
})

return jiaozhen
