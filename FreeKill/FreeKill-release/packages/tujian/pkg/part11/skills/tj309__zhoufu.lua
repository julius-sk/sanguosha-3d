-- General: 军张宝 (tj309__junzhangbao) / Skill: 咒缚 (tj309__zhoufu)
-- 判定时把「咒」当判定牌的写法参考 sp/pkg/sp/skills/zhoufu.lua (FreeKill community package, GPL-3.0)，其余 original。
-- 「你令本回合除过“咒”的角色各失去1点体力」按「本回合移去过“咒”的角色」处理（与官方咒缚一致）。
local S = require "packages.tujian.pkg.summon_util"

local zhoufu = fk.CreateSkill {
  name = "tj309__zhoufu",
}

Fk:loadTranslationTable{
  ["tj309__zhoufu"] = "咒缚",
  [":tj309__zhoufu"] = "出牌阶段限一次或“影兵”受到伤害后，你可以将一张手牌扣置于一名武将牌旁没有“咒”的其他角色的武将牌旁，称为“咒”。当有“咒”的角色判定时，将“咒”作为判定牌然后你获得该角色所有该花色的牌并令一名“影兵”回满体力；一名角色的回合结束时，你令本回合除过“咒”的角色各失去1点体力。有“咒”的角色使用与“咒”花色相同的牌时，你展示该“咒”然后摸与该“咒”牌字数相等数量的牌；若这是你第二次因该“咒”摸牌，则移去该“咒”。有“咒”的角色死亡时，你在其座次召唤一个“影兵”。",
  ["#tj309__zhoufu"] = "咒缚：将一张手牌扣置于一名没有“咒”的其他角色的武将牌旁",
  ["#tj309__zhoufu-put"] = "咒缚：你可以将一张手牌扣置为一名其他角色的“咒”",
  ["#tj309__zhoufu-heal"] = "咒缚：令一个“影兵”回满体力",
  ["$tj309__zhou"] = "咒",
}

local PILE = "$tj309__zhou"
local UNIT = "tj309__yingbing_unit"

local function noZhou(player)
  return table.filter(player.room:getOtherPlayers(player, false), function(p) return #p:getPile(PILE) == 0 end)
end

zhoufu:addEffect("active", {
  anim_type = "control",
  prompt = "#tj309__zhoufu",
  card_num = 1,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(zhoufu.name, Player.HistoryPhase) == 0 and not player:isKongcheng()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected == 0 and table.contains(player:getCardIds("h"), to_select)
  end,
  target_filter = function(self, player, to_select, selected, cards)
    return #selected == 0 and to_select ~= player and #to_select:getPile(PILE) == 0
  end,
  on_use = function(self, room, effect)
    local target = effect.tos[1]
    room:setCardMark(Fk:getCardById(effect.cards[1]), "tj309__zhou_owner", effect.from.id)
    target:addToPile(PILE, effect.cards, false, zhoufu.name)
  end,
})

-- “影兵”受到伤害后也可以发动
zhoufu:addEffect(fk.Damaged, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhoufu.name) and target.general == UNIT and S.ownerOf(target) == player and
      not player:isKongcheng() and #noZhou(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos, cards = player.room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1, max_card_num = 1, min_num = 1, max_num = 1,
      targets = noZhou(player),
      pattern = ".|.|.|hand",
      prompt = "#tj309__zhoufu-put",
      skill_name = zhoufu.name,
      cancelable = true,
    })
    if #tos > 0 and #cards > 0 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local dat = event:getCostData(self)
    player.room:setCardMark(Fk:getCardById(dat.cards[1]), "tj309__zhou_owner", player.id)
    dat.tos[1]:addToPile(PILE, dat.cards, false, zhoufu.name)
  end,
})

-- 有“咒”的角色判定时，将“咒”作为判定牌
zhoufu:addEffect(fk.StartJudge, {
  can_refresh = function(self, event, target, player, data)
    return target == player and #player:getPile(PILE) > 0
  end,
  on_refresh = function(self, event, target, player, data)
    local id = player:getPile(PILE)[1]
    data.card = Fk:getCardById(id)
    data.extra_data = data.extra_data or {}
    data.extra_data.tj309__zhou = id
    player.room:addPlayerMark(player, "tj309__zhou_removed-turn")
  end,
})

zhoufu:addEffect(fk.FinishJudge, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhoufu.name) and data.extra_data and data.extra_data.tj309__zhou and data.card
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(target:getCardIds("hej"), function(id)
      return Fk:getCardById(id).suit == data.card.suit
    end)
    if #ids > 0 and target ~= player then
      room:obtainCard(player, ids, false, fk.ReasonPrey, player, zhoufu.name)
    end
    if player.dead then return end
    local units = table.filter(S.unitsOf(player, UNIT), function(u) return u:isWounded() end)
    if #units > 0 then
      local tos = room:askToChoosePlayers(player, {
        targets = units, min_num = 1, max_num = 1,
        prompt = "#tj309__zhoufu-heal", skill_name = zhoufu.name, cancelable = false,
      })
      local u = tos[1]
      room:recover{ who = u, num = u.maxHp - u.hp, recoverBy = player, skillName = zhoufu.name }
    end
  end,
})

-- 一名角色的回合结束时，本回合移去过“咒”的角色各失去1点体力
zhoufu:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhoufu.name) and table.find(player.room.alive_players, function(p)
      return p:getMark("tj309__zhou_removed-turn") > 0
    end) ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getAlivePlayers()) do
      if not p.dead and p:getMark("tj309__zhou_removed-turn") > 0 then
        room:setPlayerMark(p, "tj309__zhou_removed-turn", 0)
        room:loseHp(p, 1, zhoufu.name)
      end
    end
  end,
})

-- 有“咒”的角色使用与“咒”花色相同的牌时
zhoufu:addEffect(fk.CardUsing, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(zhoufu.name) or #target:getPile(PILE) == 0 then return false end
    local c = Fk:getCardById(target:getPile(PILE)[1])
    return c.suit ~= Card.NoSuit and c.suit == data.card.suit
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = target:getPile(PILE)[1]
    local c = Fk:getCardById(id)
    room:showCards({ id }, target)
    local n = Fk:translate(c.trueName, "zh_CN"):len()
    player:drawCards(n, zhoufu.name)
    room:addCardMark(c, "tj309__zhou_drawn")
    if c:getMark("tj309__zhou_drawn") >= 2 and table.contains(target:getPile(PILE), id) then
      room:setCardMark(c, "tj309__zhou_drawn", 0)
      room:addPlayerMark(target, "tj309__zhou_removed-turn")
      room:moveCardTo(id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, zhoufu.name, nil, true)
    end
  end,
})

-- 有“咒”的角色死亡时，在其座次召唤一个“影兵”
zhoufu:addEffect(fk.Death, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhoufu.name) and #target:getPile(PILE) > 0 and S.summonYingbing ~= nil
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    S.summonYingbing(player, target)
  end,
})

-- AI：把最不值钱的一张手牌（不用【桃】）作为“咒”扣给手牌最多的敌人（其用同花色牌时我摸牌）。
local function zhouPlan(ai, targets)
  local cards = table.filter(ai.player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
  if #cards == 0 then return nil end
  ai:sortCards(cards, "keep_value")
  local best
  for _, p in ipairs(targets) do
    if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
  end
  if best then return { cards[1] }, best end
end
zhoufu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then -- 影兵受伤后的放咒、回满选人
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local cards, to = zhouPlan(ai, ai:getEnabledTargets())
    if cards then return { cards, { to } }, 50 end
  end,
})
zhoufu:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local cards = zhouPlan(ai, ai:getEnabledTargets())
    if not cards then return nil, 0 end
    return cards, 1
  end,
  choose_players = function(self, ai)
    local _, to = zhouPlan(ai, ai:getEnabledTargets())
    if not to then return nil, 0 end
    return { to }, 1
  end,
})
-- 判定后令一名影兵回满：选损失体力最多的。
zhoufu:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if not best or p:getLostHp() > best:getLostHp() then best = p end
    end
    return { best }, 1
  end,
})

return zhoufu
