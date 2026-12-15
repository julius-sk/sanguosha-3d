-- General: 谋王平 (tj122__mouwangping)
-- Skill: 诱夷 (tj122__youyi)
-- adapted from tenyear/pkg/tenyear_mou/skills/youyiw.lua

local tj122__youyi = fk.CreateSkill {
  name = "tj122__youyi",
  max_branches_use_time = {
    ["card"] = {
      [Player.HistoryTurn] = 1
    },
    ["hp"] = {
      [Player.HistoryTurn] = 1
    },
  },
}

Fk:loadTranslationTable{
  ["tj122__youyi"] = "诱夷",
  [":tj122__youyi"] = "每回合每项限一次，你成为其他角色使用的牌的目标时，你可令其本阶段出【杀】次数+1，然后你选择一项：1.弃置任意张牌并摸一张牌，然后本回合结束时摸本次弃牌数张牌；2.失去至多4点体力并令一名角色摸等量张牌，本回合结束时回复因此失去的体力。",

  ["#tj122__youyi-invoke"] = "诱夷：你可以令 %dest 本阶段使用【杀】次数+1，你选择执行一项",
  ["tj122__youyi_card"] = "弃置任意张牌并摸一张牌，回合结束摸牌",
  ["tj122__youyi_hp"] = "失去体力并令角色摸牌，回合结束回复体力",
  ["#tj122__youyi-discard"] = "诱夷：弃置任意张牌并摸一张牌，回合结束时摸等量牌",
  ["#tj122__youyi-hp"] = "诱夷：失去至多4点体力并令一名角色摸等量牌，回合结束时回复等量体力",

}

tj122__youyi:addAuxActiveSkill("#tj122__youyi_active", {
  interaction = function(self, player)
    return UI.Spin {
      from = 1,
      to = math.min(4, player.hp),
    }
  end,
  card_num = 0,
  target_num = 1,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return #selected == 0
  end,
})

tj122__youyi:addEffect(fk.TargetConfirming, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj122__youyi.name) and
      data.from and data.from ~= player and not data.from.dead and
      (tj122__youyi:withinBranchTimesLimit(player, "hp", Player.HistoryTurn) or
      tj122__youyi:withinBranchTimesLimit(player, "card", Player.HistoryTurn))
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local all_choices = { "tj122__youyi_card", "tj122__youyi_hp" }
    local choices = table.filter(all_choices, function (choice)
      return tj122__youyi:withinBranchTimesLimit(player, string.sub(choice, 8), Player.HistoryTurn)
    end)
    local choice = room:askToChoice(player, {
      skill_name = tj122__youyi.name,
      prompt = "#tj122__youyi-invoke::"..data.from.id,
      choices = choices,
      all_choices = all_choices,
      cancelable = true,
    })
    if choice == "tj122__youyi_card" then
      local cards = room:askToDiscard(player, {
        min_num = 1,
        max_num = 999,
        include_equip = true,
        skill_name = tj122__youyi.name,
        cancelable = true,
        prompt = "#tj122__youyi-discard",
        skip = true,
      })
      if #cards > 0 then
        event:setCostData(self, { cards = cards, choice = choice })
        return true
      end
    elseif choice == "tj122__youyi_hp" then
      local success, dat = room:askToUseActiveSkill(player, {
        skill_name = "#tj122__youyi_active",
        prompt = "#tj122__youyi-hp",
      })
      if success and dat then
        event:setCostData(self, { tos = dat.targets, choice = dat.interaction })
        return true
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if not data.from.dead then
      room:addPlayerMark(data.from, MarkEnum.SlashResidue.."-turn", 1)
    end
    local choice = event:getCostData(self).choice
    if choice == "tj122__youyi_card" then
      player:addSkillBranchUseHistory(tj122__youyi.name, "card", 1)
      local cards = event:getCostData(self).cards or {}
      room:throwCard(cards, tj122__youyi.name, player, player)
      if player.dead then return end
      player:drawCards(1, tj122__youyi.name)
      if player.dead then return end
      if player:getMark("@tj122__fangong") > 0 then
        room:removePlayerMark(player, "@tj122__fangong", #cards)
        if player:getMark("@tj122__fangong") == 0 then
          player:setSkillUseHistory("tj122__fangong", 0, Player.HistoryGame)
        end
      end
      room:addPlayerMark(player, "tj122__youyi_card-turn", #cards)
    else
      player:addSkillBranchUseHistory(tj122__youyi.name, "hp", 1)
      room:loseHp(player, choice, tj122__youyi.name)
      local to = event:getCostData(self).tos[1]
      if not to.dead then
        to:drawCards(choice, tj122__youyi.name)
      end
      if not player.dead then
        if player:getMark("@tj122__fangong") > 0 then
          room:removePlayerMark(player, "@tj122__fangong", choice)
          if player:getMark("@tj122__fangong") == 0 then
            player:setSkillUseHistory("tj122__fangong", 0, Player.HistoryGame)
          end
        end
        room:addPlayerMark(player, "tj122__youyi_hp-turn", choice)
      end
    end
  end,
})

tj122__youyi:addEffect(fk.TurnEnd, {
  anim_type = "support",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return player:getMark("tj122__youyi_card-turn") > 0 or player:getMark("tj122__youyi_hp-turn") > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    if player:getMark("tj122__youyi_card-turn") > 0 then
      player:drawCards(player:getMark("tj122__youyi_card-turn"), tj122__youyi.name)
      if player.dead then return end
    end
    if player:getMark("tj122__youyi_hp-turn") > 0 then
      room:recover{
        who = player,
        num = player:getMark("tj122__youyi_hp-turn"),
        recoverBy = player,
        skillName = tj122__youyi.name,
      }
    end
  end,
})

-- 敌人正在自己出牌阶段时不给其多一次【杀】；否则先选“弃牌换牌”（净赚一张），
-- 其次在体力≥3 且来的不是伤害牌时选“失去体力”（失去1~2点，回合结束回复）。
local keep_names = { "jink", "peach", "nullification", "analeptic" }
tj122__youyi:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    local from = ai.room:getPlayerById(tonumber(ai.data[6]:split(":")[3]))
    if from and ai:isEnemy(from) and from == ai.room.current and from.phase == Player.Play then
      return { "Cancel" }, 0
    end
    if table.contains(choices, "tj122__youyi_card") and table.find(player:getCardIds("h"), function(id)
      return not table.contains(keep_names, Fk:getCardById(id).trueName)
    end) then
      return { "tj122__youyi_card" }, 1
    end
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = use and use.data.card
    if table.contains(choices, "tj122__youyi_hp") and player.hp >= 3 and card and not card.is_damage_card then
      return { "tj122__youyi_hp" }, 1
    end
    return { "Cancel" }, 0
  end,
})
-- 弃一半手牌（至少一张），不弃闪、桃、无懈、酒
tj122__youyi:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local player = ai.player
    local cards = table.filter(ai:getEnabledCards(), function(id)
      return table.contains(player:getCardIds("h"), id) and not table.contains(keep_names, Fk:getCardById(id).trueName)
    end)
    ai:sortCards(cards, "keep_value")
    local n = math.max(1, player:getHandcardNum() // 2)
    return table.slice(cards, 1, n + 1), 1
  end,
})
-- “失去体力”分支的面板：失去 min(2, 体力-2) 点，令手牌最少的友方（含自己）摸牌
tj122__youyi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "#tj122__youyi_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "AskForUseActiveSkill" then return end
    local n = math.min(2, ai.player.hp - 2)
    if n < 1 then return end
    local to
    for _, p in ipairs(ai.room.alive_players) do
      if ai:isFriend(p) and (not to or p:getHandcardNum() < to:getHandcardNum()) then to = p end
    end
    ai.handler:update("Interaction", "1", "update", n)
    return { {}, { to }, n }, 1
  end,
})

return tj122__youyi
