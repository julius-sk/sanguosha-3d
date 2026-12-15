-- General: tj149__dongyun (董允)  Skill: 秉正
-- adapted from ol/pkg/xinghe/skills/bingzheng.lua (FreeKill community package, GPL-3.0)

local tj149__bingzheng = fk.CreateSkill{
  name = "tj149__bingzheng",
}

Fk:loadTranslationTable{
  ["tj149__bingzheng"] = "秉正",
  [":tj149__bingzheng"] = "出牌阶段结束时，你可以令手牌数不等于体力值的一名角色弃置一张手牌或摸一张牌。然后若其手牌数等于体力值，你摸一张牌，且可以交给该角色一张牌。",

  ["#tj149__bingzheng-choose"] = "秉正：令一名角色执行一项，然后若其手牌数等于体力值，你摸一张牌且可以交给其一张牌",
  ["#tj149__bingzheng-give"] = "秉正：你可以交给 %dest 一张牌",
  ["tj149__bingzheng_discard"] = "弃置一张手牌",

}

tj149__bingzheng:addAuxActiveSkill("tj149__bingzheng_active", {
  card_num = 0,
  target_num = 1,
  interaction = UI.OptionBox { options = { "draw1", "tj149__bingzheng_discard" }, direct_send = true },
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select:getHandcardNum() ~= to_select.hp
  end,
  refresh_interaction = function(self, player, selected_cards, selected_targets, extra_data)
    if #selected_targets == 1 then
      if selected_targets[1]:isKongcheng() then
        return { "draw1" }
      end
      return { "draw1", "tj149__bingzheng_discard" }
    end
    return {}
  end
})

tj149__bingzheng:addEffect(fk.EventPhaseEnd, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj149__bingzheng.name) and player.phase == Player.Play and
      table.find(player.room.alive_players, function(p)
        return p:getHandcardNum() ~= p.hp
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "tj149__bingzheng_active",
      prompt = "#tj149__bingzheng-choose",
      cancelable = true,
    })
    if success and dat then
      event:setCostData(self, {tos = dat.targets, choice = dat.interaction})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    if choice == "draw1" then
      to:drawCards(1, tj149__bingzheng.name)
    else
      room:askToDiscard(to, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj149__bingzheng.name,
        cancelable = false,
      })
    end
    if player.dead then return end
    if to:getHandcardNum() == to.hp then
      player:drawCards(1, tj149__bingzheng.name)
      if to ~= player and not to.dead and not player.dead then
        local card = room:askToCards(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = tj149__bingzheng.name,
          prompt = "#tj149__bingzheng-give::"..to.id,
          cancelable = true,
        })
        if #card > 0 then
          room:obtainCard(to, card, false, fk.ReasonGive, player, tj149__bingzheng.name)
        end
      end
    end
  end,
})

-- AI：队友摸牌、敌人弃牌，能凑成「手牌数=体力值」（自己摸一张）的优先；给牌只给队友
tj149__bingzheng:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "tj149__bingzheng_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local best, best_val = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local n = p:getHandcardNum()
      if ai:isFriend(p) then
        local v = 1 + (n + 1 == p.hp and 2 or 0)
        if v > best_val then best, best_val = { {}, { p }, "draw1" }, v end
      elseif ai:isEnemy(p) and n > 0 then
        local v = 1 + (n - 1 == p.hp and 1 or 0)
        if v > best_val then best, best_val = { {}, { p }, "tj149__bingzheng_discard" }, v end
      end
    end
    return best, best_val
  end,
})
tj149__bingzheng:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local parts = (ai.data[2] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    if not (to and ai:isFriend(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards < 2 then return {}, 0 end
    return { cards[1] }, 1
  end,
})

return tj149__bingzheng
