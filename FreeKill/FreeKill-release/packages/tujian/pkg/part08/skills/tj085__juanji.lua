-- General: 任婉 (tj085__renwan)
-- Skill: 狷急 (tj085__juanji)
-- adapted from tenyear/pkg/tenyear_huicui/skills/juanji.lua

local tj085__juanji = fk.CreateSkill {
  name = "tj085__juanji",
}

Fk:loadTranslationTable{
  ["tj085__juanji"] = "狷急",
  [":tj085__juanji"] = "出牌阶段每项限一次，你可以：1.令你与一名其他角色各回复X点体力，然后对你与其各造成X点伤害；2.弃置至多X名其他角色各一张牌，然后你翻面；3.摸X张牌，然后你弃置一张牌。（X为本回合此技能发动次数）",

  ["#tj085__juanji"] = "狷急：你可以执行一项",
  ["tj085__juanji_recover"] = "与一名其他角色各回复%arg点体力，然后对你与其各造成%arg点伤害",
  ["tj085__juanji_discard"] = "弃置至多%arg名其他角色各一张牌，然后你翻面",
  ["tj085__juanji_draw"] = "摸%arg张牌，然后弃置一张牌",

}

tj085__juanji:addEffect("active", {
  anim_type = "control",
  prompt = "#tj085__juanji",
  interaction = function (self, player)
    local n = player:usedSkillTimes(tj085__juanji.name, Player.HistoryTurn) + 1
    local all_choices = { "tj085__juanji_recover:::"..n, "tj085__juanji_discard:::"..n, "tj085__juanji_draw:::"..n }
    local choices = table.filter(all_choices, function (choice)
      return not table.contains(player:getTableMark("tj085__juanji-phase"), string.split(choice, ":")[1])
    end)
    return UI.ComboBox { choices = choices, all_choices = all_choices}
  end,
  card_num = 0,
  min_target_num = 0,
  can_use = function(self, player)
    return #player:getTableMark("tj085__juanji-phase") < 3
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    if self.interaction.data:startsWith("tj085__juanji_recover") then
      return #selected == 0 and to_select ~= player
    elseif self.interaction.data:startsWith("tj085__juanji_discard") then
      return #selected <= player:usedSkillTimes(tj085__juanji.name, Player.HistoryTurn) and
        to_select ~= player
    elseif self.interaction.data:startsWith("tj085__juanji_draw") then
      return false
    end
  end,
  feasible = function (self, player, selected, selected_cards, card)
    if self.interaction.data:startsWith("tj085__juanji_recover") then
      return #selected == 1
    elseif self.interaction.data:startsWith("tj085__juanji_discard") then
      return #selected > 0 and #selected <= player:usedSkillTimes(tj085__juanji.name, Player.HistoryTurn) + 1
    elseif self.interaction.data:startsWith("tj085__juanji_draw") then
      return #selected == 0
    end
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local choice = string.split(self.interaction.data, ":")[1]
    room:addTableMark(player, "tj085__juanji-phase", choice)
    local n = player:usedSkillTimes(tj085__juanji.name, Player.HistoryTurn)
    if choice == "tj085__juanji_recover" then
      local target = effect.tos[1]
      room:recover{
        who = player,
        num = n,
        recoverBy = player,
        skillName = tj085__juanji.name,
      }
      if not target.dead then
        room:recover{
          who = target,
          num = n,
          recoverBy = player,
          skillName = tj085__juanji.name,
        }
      end
      if not player.dead then
        room:damage{
          from = player,
          to = player,
          damage = n,
          skillName = tj085__juanji.name,
        }
      end
      if not target.dead then
        room:damage{
          from = player,
          to = target,
          damage = n,
          skillName = tj085__juanji.name,
        }
      end
    elseif choice == "tj085__juanji_discard" then
      room:sortByAction(effect.tos)
      for _, p in ipairs(effect.tos) do
        if player.dead then return end
        if not p.dead and not p:isNude() then
          local card = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = tj085__juanji.name,
          })
          room:throwCard(card, tj085__juanji.name, p, player)
        end
      end
      if not player.dead then
        player:turnOver()
      end
    elseif choice == "tj085__juanji_draw" then
      player:drawCards(n, tj085__juanji.name)
      if not player.dead then
        room:askToDiscard(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = tj085__juanji.name,
          cancelable = false,
        })
      end
    end
  end,
})

-- AI：三项分别估值。回复+伤害：只在自己不会因此掉到 0 体力时，对满血敌人或互相受伤的队友用；
-- 弃牌：弃至多 X 名敌人各一张（背面朝上时翻回来是加分，正面时要扣分）；摸牌：X 张换一张。
tj085__juanji:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local p, room = ai.player, ai.room
    local spec = Fk.skills[self.skill_name]:interaction(p)
    local x = p:usedSkillTimes(self.skill_name, Player.HistoryTurn) + 1
    local best, best_v = nil, 0
    local function net(q) return math.min(x, q:getLostHp()) - x end
    for _, c in ipairs(spec and spec.choices or {}) do
      local kind = c:split(":")[1]
      local cand, v = nil, 0
      if kind == "tj085__juanji_draw" then
        cand, v = { {}, {}, c }, 40 * (x - 1) + 5
      elseif kind == "tj085__juanji_discard" then
        local tos = {}
        for _, q in ipairs(room:getOtherPlayers(p, false)) do
          if ai:isEnemy(q) and not q:isNude() and #tos < x then table.insert(tos, q) end
        end
        if #tos > 0 then cand, v = { {}, tos, c }, 60 * #tos + (p.faceup and -330 or 330) end
      elseif kind == "tj085__juanji_recover" and p.hp + net(p) >= 1 then
        for _, q in ipairs(room:getOtherPlayers(p, false)) do
          local tv = 200 * net(q) * (ai:isEnemy(q) and -1 or 1)
          if ai:isEnemy(q) and q.hp + net(q) <= 0 then tv = tv + 200 end
          local sv = 200 * net(p)
          if p.hp + net(p) == 1 and p.hp > 1 and p:hasSkill("tj085__renshuang") then sv = sv + 150 end
          if tv + sv > v then cand, v = { {}, { q }, c }, tv + sv end
        end
      end
      if cand and v > best_v then best, best_v = cand, v end
    end
    return best, best_v
  end,
})

return tj085__juanji
