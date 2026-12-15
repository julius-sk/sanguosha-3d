-- General: tj091__chenlin (陈琳)  Skill: tj091__bifa (笔伐)
-- adapted from sp/pkg/sp/skills/bifa.lua (GPL-3.0)
local bifa = fk.CreateSkill {
  name = "tj091__bifa",
}

Fk:loadTranslationTable{
  ["tj091__bifa"] = "笔伐",
  [":tj091__bifa"] = "当你受到一点伤害后，你可以将一张手牌扣置于一名其他角色的武将牌上。有“笔伐”牌的角色回合开始时，依次观看“笔伐”牌并选择一项：1.交给你一张与此牌类别相同的手牌，然后获得此牌并本回合随机一个非锁定技失效；2.移去此牌，然后失去当前的半数体力（向上取整）。",

  ["$tj091__bifa"] = "笔伐",
  ["#tj091__bifa-choose"] = "笔伐：你可以将一张手牌扣置于一名其他角色的武将牌上",
  ["#tj091__bifa-give"] = "笔伐：“笔伐”牌为%arg。交给 %src 一张%arg2并获得此牌（本回合随机一个非锁定技失效）；或点“取消”移去此牌并失去半数体力",
  ["#tj091__bifa_invalid"] = "%from 的技能“%arg”本回合失效",
}

local PILE = "$tj091__bifa"

bifa:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(bifa.name) and not player:isKongcheng() and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".|.|.|hand",
      prompt = "#tj091__bifa-choose",
      skill_name = bifa.name,
      cancelable = true,
    })
    if tos and cards and #tos > 0 and #cards > 0 then
      event:setCostData(self, {tos = tos, cards = cards})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1]
    -- remember who placed which card (several sources may target the same player)
    room:addTableMark(to, "tj091__bifa_src", {dat.cards[1], player.id})
    to:addToPile(PILE, dat.cards, false, bifa.name, player, player)
  end,
})

bifa:addEffect(fk.TurnStart, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    -- resolved once, by the pile owner himself
    return target == player and #player:getPile(PILE) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, id in ipairs(table.simpleClone(player:getPile(PILE))) do
      if player.dead then break end
      if table.contains(player:getPile(PILE), id) then
        local src
        for _, rec in ipairs(player:getTableMark("tj091__bifa_src")) do
          if rec[1] == id then
            src = room:getPlayerById(rec[2])
          end
        end
        local card = Fk:getCardById(id)
        local given = {}
        if src and not src.dead and not player:isKongcheng() then
          given = room:askToCards(player, {
            min_num = 1,
            max_num = 1,
            include_equip = false,
            pattern = ".|.|.|hand|.|"..card:getTypeString(),
            prompt = "#tj091__bifa-give:"..src.id.."::"..card:toLogString()..":"..card:getTypeString(),
            skill_name = bifa.name,
            cancelable = true,
          }) or {}
        end
        if #given > 0 then
          room:moveCardTo(given, Card.PlayerHand, src, fk.ReasonGive, bifa.name, nil, false, player)
          if not player.dead and table.contains(player:getPile(PILE), id) then
            room:moveCardTo(id, Card.PlayerHand, player, fk.ReasonJustMove, bifa.name, nil, false, player)
          end
          if not player.dead then
            local skills = table.filter(player:getSkillNameList(), function(s)
              local sk = Fk.skills[s]
              return sk ~= nil and player:hasSkill(s) and not sk:hasTag(Skill.Compulsory)
            end)
            if #skills > 0 then
              local s = table.random(skills)
              room:invalidateSkill(player, s, "-turn", bifa.name)
              room:sendLog{
                type = "#tj091__bifa_invalid",
                from = player.id,
                arg = s,
                toast = true,
              }
            end
          end
        else
          room:moveCardTo(id, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, bifa.name, nil, true, player)
          if not player.dead and player.hp > 0 then
            room:loseHp(player, (player.hp + 1) // 2, bifa.name)
          end
        end
      end
    end
    if not player.dead and #player:getPile(PILE) == 0 then
      room:setPlayerMark(player, "tj091__bifa_src", 0)
    end
  end,
})

-- AI：受伤后把一张手牌扣给手牌最少的敌人（同数取体力低的），优先扣装备牌，其次锦囊（对方越难交出同类牌越好）。
-- 自己身上有“笔伐”时：有同类手牌就交最不值钱的一张（否则要失去半数体力）。
local typeRank = { [Card.TypeEquip] = 1, [Card.TypeTrick] = 2, [Card.TypeBasic] = 3 }
local function bifaPlan(ai)
  if ai.mem.tj091_bifa ~= nil then return ai.mem.tj091_bifa end
  local plan = false
  local cards = ai:getEnabledCards()
  ai:sortCards(cards, "keep_value")
  table.sort(cards, function(a, b) return typeRank[Fk:getCardById(a).type] < typeRank[Fk:getCardById(b).type] end)
  local best
  for _, p in ipairs(ai:getEnabledTargets()) do
    if ai:isEnemy(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum() or
      (p:getHandcardNum() == best:getHandcardNum() and p.hp < best.hp)) then
      best = p
    end
  end
  if best and #cards > 0 then plan = { best, { cards[1] } } end
  ai.mem.tj091_bifa = plan
  return plan
end

bifa:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = bifaPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = bifaPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

bifa:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return bifa
