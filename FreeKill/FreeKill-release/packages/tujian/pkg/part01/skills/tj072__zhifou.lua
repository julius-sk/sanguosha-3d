-- General: tj072__caoxian (曹宪)  Skill: tj072__zhifou (知否)
-- adapted from tenyear/pkg/tenyear_huicui/skills/zhifou.lua (GPL-3.0)
local tj072__zhifou = fk.CreateSkill {
  name = "tj072__zhifou",
}

Fk:loadTranslationTable{
  ["tj072__zhifou"] = "知否",
  [":tj072__zhifou"] = "每回合每项限一次，当你使用牌结算结束后，你可以移去至少X张“翼”（X为此技能本回合发动次数）并令一名角色执行一项：1.将一张牌置为“翼”；2.弃置两张牌；3.失去1点体力。",

  ["#tj072__zhifou-invoke"] = "知否：你可以移去至少 %arg 张“翼”，然后令一名角色执行一项",
  ["#tj072__zhifou-choose"] = "知否：选择一名角色，令其执行一项",
  ["tj072__zhifou_put"] = "将一张牌置入“翼”",
  ["tj072__zhifou_discard"] = "弃置两张牌",
  ["loseHp"] = "失去1点体力",
  ["#tj072__zhifou-ask"] = "知否：你须将一张牌置为 %src 的“翼”",

}

tj072__zhifou:addAuxActiveSkill("tj072__zhifou_active", {
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    local all_choices = {"tj072__zhifou_put", "tj072__zhifou_discard", "loseHp"}
    local choices = table.filter(all_choices, function(choice)
      return not table.contains(player:getTableMark("tj072__zhifou-turn"), choice)
    end)
    return UI.ComboBox {choices = choices, all_choices = all_choices}
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0
  end,
})

tj072__zhifou:addEffect(fk.CardUseFinished, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj072__zhifou.name) and
      #player:getTableMark("tj072__zhifou-turn") < 3 and
      #player:getPile("tj072__lingxi_wing") > player:usedSkillTimes(tj072__zhifou.name, Player.HistoryTurn)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local x = player:usedSkillTimes(tj072__zhifou.name, Player.HistoryTurn) + 1
    local cards = room:askToCards(player, {
      min_num = x,
      max_num = 999,
      include_equip = false,
      pattern = ".|.|.|tj072__lingxi_wing",
      prompt = "#tj072__zhifou-invoke:::" .. x,
      skill_name = tj072__zhifou.name,
      cancelable = true,
      expand_pile = "tj072__lingxi_wing",
    })
    if #cards >= x then
      event:setCostData(self, {cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(event:getCostData(self).cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, tj072__zhifou.name)
    if player.dead then return end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj072__zhifou_active",
      prompt = "#tj072__zhifou-choose",
      cancelable = false,
      no_indicate = false,
    })
    if not (success and dat) then
      dat = {targets = room:tableRandomPick(room.alive_players, 1)}
      local all_choices = {"tj072__zhifou_put", "tj072__zhifou_discard", "loseHp"}
      dat.interaction = table.find(all_choices, function(choice)
        return not table.contains(player:getTableMark("tj072__zhifou-turn"), choice)
      end)
    end
    local to = dat.targets[1]
    local choice = dat.interaction
    room:addTableMark(player, "tj072__zhifou-turn", choice)
    if choice == "tj072__zhifou_put" then
      if player.dead or to:isNude() then return end
      local card = room:askToCards(to, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        prompt = "#tj072__zhifou-ask:"..player.id,
        skill_name = tj072__zhifou.name,
        cancelable = false,
      })
      player:addToPile("tj072__lingxi_wing", card, true, tj072__zhifou.name)
    elseif choice == "tj072__zhifou_discard" then
      room:askToDiscard(to, {
        min_num = 2,
        max_num = 2,
        include_equip = true,
        skill_name = tj072__zhifou.name,
        cancelable = false
      })
    else
      room:loseHp(to, 1, tj072__zhifou.name)
    end
  end,
})

-- AI：有敌人就发动，只移去 X 张“翼”，先移重复花色（保留花色数）；令敌人执行：失去体力 > 弃两张（牌够）> 交一张牌做“翼”。
-- 被别人的知否要求交牌做“翼”时交最不值钱的。
tj072__zhifou:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local player = ai.player
    local data = ai.data[4]
    local enabled = ai:getEnabledCards()
    if not (data.pattern or ""):find("tj072__lingxi_wing") then
      ai:sortCards(enabled, "keep_value")
      return { enabled[1] }, 0
    end
    if not table.find(ai.room:getOtherPlayers(player, false), function(p) return ai:isEnemy(p) end) then
      return {}, 0
    end
    local x = data.min_num or 1
    local wings = table.filter(player:getPile("tj072__lingxi_wing"), function(id) return table.contains(enabled, id) end)
    if #wings < x then return {}, 0 end
    local count = {}
    for _, id in ipairs(wings) do
      local s = Fk:getCardById(id).suit
      count[s] = (count[s] or 0) + 1
    end
    table.sort(wings, function(a, b) return count[Fk:getCardById(a).suit] > count[Fk:getCardById(b).suit] end)
    return table.slice(wings, 1, x + 1), 1
  end,
})

tj072__zhifou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "tj072__zhifou_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local spec = Fk.skills["tj072__zhifou_active"]:interaction(player)
    local choices = spec and spec.choices or {}
    local best, best_val, best_choice = nil, -1, nil
    for _, p in ipairs(ai.room.alive_players) do
      if ai:isEnemy(p) then
        local c, v
        if table.contains(choices, "loseHp") then
          c, v = "loseHp", 300 - p.hp * 10
        elseif table.contains(choices, "tj072__zhifou_discard") and #p:getCardIds("he") >= 2 then
          c, v = "tj072__zhifou_discard", 100 + #p:getCardIds("he")
        elseif table.contains(choices, "tj072__zhifou_put") and not p:isNude() then
          c, v = "tj072__zhifou_put", 50 + #p:getCardIds("he")
        end
        if c and v > best_val then best, best_val, best_choice = p, v, c end
      end
    end
    if not best then
      best, best_choice = player, choices[1]
      if best_choice ~= "tj072__zhifou_put" then
        for _, p in ipairs(ai.room.alive_players) do
          if p ~= player and not ai:isFriend(p) then best = p break end
        end
      end
    end
    return { {}, { best }, best_choice }, 1
  end,
})

return tj072__zhifou
