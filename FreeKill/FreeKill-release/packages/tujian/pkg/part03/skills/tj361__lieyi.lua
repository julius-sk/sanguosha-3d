-- General: tj361__jiejiping (界吉平)  Skill: 烈医
-- adapted from tenyear/pkg/tenyear_huicui/skills/lieyi.lua (FreeKill community package, GPL-3.0)

local tj361__lieyi = fk.CreateSkill {
  name = "tj361__lieyi",
}

Fk:loadTranslationTable{
  ["tj361__lieyi"] = "烈医",
  [":tj361__lieyi"] = "出牌阶段限一次，你可以选择一名其他角色并展示所有“疠”，你依次对其使用其中的可以使用的牌（无次数限制），然后将其余的牌置入弃牌堆。你以此方式每造成一次伤害你可以消除一个场上武将牌上的标记或者武将牌上的一张牌。",

  ["#tj361__lieyi"] = "烈医：你可以对一名角色使用所有“疠”！",
  ["tj361__li"] = "疠",
  ["#tj361__lieyi-use"] = "烈医：选择一张“疠”对 %dest 使用（若无法使用则置入弃牌堆）",
  ["#tj361__lieyi-second"] = "烈医：选择%arg的副目标",
  ["#tj361__lieyi-remove"] = "烈医：你可以选择一名角色，消除其武将牌上的一个标记或一张牌",
  ["#tj361__lieyi-what"] = "烈医：选择要消除 %dest 的哪个标记，或移去哪个牌堆里的一张牌",
  ["tj361__lieyi_pile"] = "武将牌上的牌：%arg",

}

tj361__lieyi:addEffect("active", {
  anim_type = "offensive",
  prompt = "#tj361__lieyi",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj361__lieyi.name, Player.HistoryPhase) == 0 and #player:getPile("tj361__li") > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and to_select ~= player
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    room:setPlayerMark(player, "tj361__lieyi_using-phase", 1)
    room:showCards(player:getPile("tj361__li"))
    -- 你以此法每造成一次伤害，可以消除场上一名角色武将牌上的一个标记或武将牌上的一张牌
    local function removeOne()
      local function marksOf(p)
        local ret = {}
        for name, v in pairs(p.mark) do
          if name:startsWith("@") and v ~= 0 then table.insert(ret, name) end
        end
        table.sort(ret)
        return ret
      end
      local function pilesOf(p)
        local ret = {}
        for name, ids in pairs(p.special_cards) do
          if #ids > 0 then table.insert(ret, name) end
        end
        table.sort(ret)
        return ret
      end
      local targets = table.filter(room.alive_players, function(p)
        return #marksOf(p) > 0 or #pilesOf(p) > 0
      end)
      if #targets == 0 then return end
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj361__lieyi-remove",
        skill_name = tj361__lieyi.name,
        cancelable = true,
      })[1]
      if not to then return end
      local choices = marksOf(to)
      for _, name in ipairs(pilesOf(to)) do
        table.insert(choices, "tj361__lieyi_pile:::" .. name)
      end
      local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = tj361__lieyi.name,
        prompt = "#tj361__lieyi-what::" .. to.id,
      })
      if choice:startsWith("tj361__lieyi_pile") then
        local pile = string.split(choice, ":")[4]
        local ids = to:getPile(pile)
        local id = ids[1]
        if #ids > 1 then
          id = room:askToChooseCard(player, {
            target = to,
            flag = { card_data = { { pile, ids } } },
            skill_name = tj361__lieyi.name,
          })
        end
        if id then
          room:moveCardTo(id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj361__lieyi.name, nil, true, player)
        end
      else
        local v = to:getMark(choice)
        if type(v) == "number" and v > 1 then
          room:removePlayerMark(to, choice, 1)
        else
          room:setPlayerMark(to, choice, 0)
        end
      end
    end
    while #player:getPile("tj361__li") > 0 and not player.dead and not target.dead do
      if target.dead then break end
      local id = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        pattern = ".|.|.|tj361__li",
        prompt = "#tj361__lieyi-use::" .. target.id,
        skill_name = "tj361__li",
        cancelable = false,
        expand_pile = "tj361__li",
      })[1]
      local card = Fk:getCardById(id)
      -- 牌面只写了「无次数限制」，所以距离限制照常
      if player:canUseTo(card, target, {bypass_times = true}) then
        if card.skill:getMinTargetNum(player) == 2 then
          local seconds = {}
          for _, second in ipairs(room:getOtherPlayers(target, false)) do
            if card.skill:modTargetFilter(player, second, {target}, card) then
              table.insert(seconds, second)
            end
          end
          if #seconds > 0 then
            local second = room:askToChoosePlayers(player, {
              targets = seconds,
              min_num = 1,
              max_num = 1,
              prompt = "#tj361__lieyi-second:::" .. card:toLogString(),
              skill_name = tj361__lieyi.name,
              cancelable = false,
            })[1]
            -- fix 2026-12-14：本技能的 ChoosePlayers AI 在没有敌人时返回 {}，副目标为 nil，
            -- tos 变成 {目标}，借刀 on_use 配对出空副目标 {{}} → collateral.lua:56 崩溃；兜底随机选一个
            if not (second and table.contains(seconds, second)) then second = table.random(seconds) end
            -- 【借刀杀人】的 on_use 会把 tos 两两配对成「目标+副目标」，所以副目标直接放在 tos 里
            -- （games2 2026-12-13：曾传 tos={target}, subTos={second}，配对后副目标变成空表，
            -- collateral.lua:56 attempt to concatenate a nil value (field 'id')）
            room:useCard{
              from = player,
              tos = {target, second},
              card = card,
              extraUse = true,
            }
          else
            room:moveCardTo(card, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj361__lieyi.name, nil, true, player)
          end
        else
          local use = {
            from = player,
            tos = {target},
            card = card,
            extraUse = true,
          }
          room:useCard(use)
          if use.damageDealt and not player.dead then
            local n = 0
            for _ in pairs(use.damageDealt) do n = n + 1 end
            for _ = 1, n do
              if player.dead then break end
              removeOne()
            end
          end
        end
      else
        room:moveCardTo(card, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj361__lieyi.name, nil, true, player)
      end
    end
    if player.dead then return end
    if #player:getPile("tj361__li") > 0 then
      room:moveCardTo(player:getPile("tj361__li"), Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj361__lieyi.name, nil, true, player)
    end
    room:setPlayerMark(player, "tj361__lieyi_using-phase", 0)
  end,
})

-- 对“疠”里能用的伤害牌收益最高的敌人发动（至少有一张【杀】/【决斗】等伤害牌）
tj361__lieyi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local player = ai.player
    local pile = player:getPile("tj361__li")
    local best, best_n = nil, 0
    for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
      -- 避开“疠”里有能对其使用的【借刀杀人】类（两目标）牌的目标：技能对它的处理会报错（见报告）
      local twoTarget = table.find(pile, function(id)
        local c = Fk:getCardById(id)
        return c.skill:getMinTargetNum(player) == 2 and player:canUseTo(c, p, { bypass_times = true })
      end)
      if ai:isEnemy(p) and not twoTarget then
        local n = #table.filter(pile, function(id)
          local c = Fk:getCardById(id)
          return c.is_damage_card and player:canUseTo(c, p, { bypass_times = true })
        end)
        if n > best_n or (n == best_n and best and n > 0 and p.hp < best.hp) then best, best_n = p, n end
      end
    end
    if not best then return nil end
    return { {}, { best } }, 60 * best_n
  end,
})
-- 每造成一次伤害可清除一个标记/武将牌上的牌：只清敌人的
tj361__lieyi:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    return {}, 0
  end,
})

return tj361__lieyi
