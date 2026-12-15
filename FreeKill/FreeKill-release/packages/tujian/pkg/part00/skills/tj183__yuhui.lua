-- General: 威孙权 (tj183__weisunquan)
-- Skill: 御麾 (tj183__yuhui)
-- adapted from tenyear/pkg/tenyear_wei/skills/yuhui.lua (GPL-3.0)
local tj183__yuhui = fk.CreateSkill {
  name = "tj183__yuhui",
  tags = { Skill.Lord },
}

Fk:loadTranslationTable{
  ["tj183__yuhui"] = "御麾",
  [":tj183__yuhui"] = "主公技，结束阶段，选择一名其他吴势力角色，其出牌阶段开始时可选择交给你一张红色基本牌并发动一次X为1的“斡衡”。",

  ["#tj183__yuhui-choose"] = "御麾：选择一名吴势力角色，其出牌阶段开始时可以交给你一张牌发动“斡衡”",
  ["@@tj183__yuhui"] = "御麾",
  ["#tj183__yuhui-active"] = "御麾：是否交给 %src 一张红色基本牌，令一名角色摸或弃一张牌？",
}

tj183__yuhui:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(tj183__yuhui.name) and player.phase == Player.Finish and
      table.find(player.room.alive_players, function (p)
        return p ~= player and p.kingdom == "wu"
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room.alive_players, function (p)
      return p ~= player and p.kingdom == "wu"
    end)
    local to = room:askToChoosePlayers(player, {
      skill_name = tj183__yuhui.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#tj183__yuhui-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:addTableMarkIfNeed(to, "@@tj183__yuhui", player.id)
  end,
})

tj183__yuhui:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function (self, event, target, player, data)
    return
      target.phase == Player.Play and
      table.contains(target:getTableMark("@@tj183__yuhui"), player.id) and
      target:isAlive() and
      player:isAlive() and
      table.find(target:getCardIds("he"), function(id)
        local card = Fk:getCardById(id)
        return card.color == Card.Red and card.type == Card.TypeBasic
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    room:removeTableMark(target, "@@tj183__yuhui", player.id)

    local card = room:askToCards(target, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      pattern = ".|.|heart,diamond|.|.|basic",
      prompt = "#tj183__yuhui-active:"..player.id,
      skill_name = tj183__yuhui.name,
    })
    if #card > 0 then
      event:setCostData(self, {cards = card})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:moveCardTo(event:getCostData(self).cards, Card.PlayerHand, player, fk.ReasonGive, tj183__yuhui.name, nil, false, target)
    if target.dead then return end
    local success, dat = room:askToUseActiveSkill(target, {
      skill_name = "tj183__woheng",
      prompt = "#tj183__woheng:::1",
      cancelable = true,
      no_indicate = false,
      skip = true,
    })
    if success and dat then
      player:addSkillUseHistory("tj183__woheng", 1)
      local to = dat.targets[1]
      if dat.interaction == "draw_card" then
        to:drawCards(1, "tj183__woheng")
      else
        room:askToDiscard(to, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = "tj183__woheng",
          cancelable = false,
        })
      end
      if target.dead then return end
      if to:getHandcardNum() ~= target:getHandcardNum() then
        target:drawCards(2, "tj183__woheng")
      end
    end
  end,
})

tj183__yuhui:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function (self, event, target, player, data)
    return target == player and player:getMark("@@tj183__yuhui") ~= 0
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj183__yuhui", 0)
  end,
})

-- AI：主公只选吴势力队友（手牌多的优先）；被选的角色只给队友主公交牌，交最不值钱的红色基本牌（不交【桃】）。
-- 交牌后借用的“斡衡”走 tj183__woheng 的出牌策略。
tj183__yuhui:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
tj183__yuhui:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local lord = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[2]))
    if not lord or not ai:isFriend(lord) then return {}, 0 end
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj183__yuhui
