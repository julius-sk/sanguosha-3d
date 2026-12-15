-- General: 周处 (tj233__zhouchu) / Skill: 除害 (tj233__chuhai)
-- original (name after mobile/pkg/mobile_shiji/skills/chuhai.lua)
local chuhai = fk.CreateSkill {
  name = "tj233__chuhai",
}

Fk:loadTranslationTable{
  ["tj233__chuhai"] = "除害",
  [":tj233__chuhai"] = "准备阶段或当你收到伤害后，你可以与其他角色进行一次拼点。若你赢：你摸你已损失的体力值数量的牌；若你没赢：你重铸一张牌。",

  ["#tj233__chuhai-choose"] = "除害：你可以与一名其他角色拼点，若赢，你摸已损失体力值张牌；否则你重铸一张牌",
  ["#tj233__chuhai-recast"] = "除害：请重铸一张牌",
}

local spec = {
  anim_type = "offensive",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return player:canPindian(p)
    end)
    if #targets == 0 then return false end
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      prompt = "#tj233__chuhai-choose",
      skill_name = chuhai.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local pindian = player:pindian({to}, chuhai.name)
    if player.dead then return end
    if pindian.results[to] and pindian.results[to].winner == player then
      if player:getLostHp() > 0 then
        player:drawCards(player:getLostHp(), chuhai.name)
      end
    elseif not player:isNude() then
      local cards = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = true,
        skill_name = chuhai.name,
        prompt = "#tj233__chuhai-recast",
        cancelable = false,
      })
      if #cards > 0 then
        room:recastCard(cards, player, chuhai.name)
      end
    end
  end,
}

chuhai:addEffect(fk.EventPhaseStart, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chuhai.name) and player.phase == Player.Start and
      not player:isKongcheng()
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

chuhai:addEffect(fk.Damaged, {
  anim_type = spec.anim_type,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chuhai.name) and not player:isKongcheng()
  end,
  on_cost = spec.on_cost,
  on_use = spec.on_use,
})

-- AI: pindian an enemy (fewest hand cards) only when winning pays: 2+ lost hp, or 1 lost hp and a big card (J+)
chuhai:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local lost = ai.player:getLostHp()
    local top = 0
    for _, id in ipairs(ai.player:getCardIds("h")) do top = math.max(top, Fk:getCardById(id).number) end
    if lost < 1 or (lost < 2 and top < 11) then return {}, 0 end
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return best and { best } or {}, 1
  end,
})
-- AI: recast my cheapest card
chuhai:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return chuhai
