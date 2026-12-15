-- General: 谋小乔 (tj201__mouxiaoqiao) / Skill: 天香 (tj201__tianxiang)
-- original（转移伤害的写法参照 shzl 小乔〖天香〗：防止原伤害，由原伤害来源对新目标造成等量伤害）
local tianxiang = fk.CreateSkill{
  name = "tj201__tianxiang",
}

Fk:loadTranslationTable{
  ["tj201__tianxiang"] = "天香",
  [":tj201__tianxiang"] = "当你受到伤害时，你可以展示两张手牌，令一名其他角色选择并获得其中一张牌，若其获得的牌花色为：♥，将此伤害转移给其；非♥，其本回合不能使用同类型的手牌。",

  ["#tj201__tianxiang-invoke"] = "天香：你可以展示两张手牌并选择一名其他角色，令其获得其中一张",
  ["#tj201__tianxiang-get"] = "天香：获得其中一张牌。若为♥，%src 受到的伤害转移给你；否则你本回合不能使用同类型的手牌",
  ["@tj201__tianxiang-turn"] = "天香禁",
}

tianxiang:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tianxiang.name) and player:getHandcardNum() >= 2 and
      #player.room:getOtherPlayers(player, false) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 2,
      max_card_num = 2,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".|.|.|hand",
      skill_name = tianxiang.name,
      prompt = "#tj201__tianxiang-invoke",
      cancelable = true,
      will_throw = false,
    })
    if #tos == 1 and #cards == 2 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local cards = event:getCostData(self).cards
    room:showCards(cards, player)
    if to.dead then return end
    cards = table.filter(cards, function(id) return table.contains(player:getCardIds("h"), id) end)
    if #cards == 0 then return end
    local id = cards[1]
    if #cards > 1 then
      id = room:askToChooseCard(to, {
        target = player,
        flag = { card_data = { { tianxiang.name, cards } } },
        skill_name = tianxiang.name,
        prompt = "#tj201__tianxiang-get:" .. player.id,
      })
    end
    -- 花色按牌在小乔手里时的花色算（〖红颜〗把♠手牌视为♥），即展示出来的花色
    local card = Fk:getCardById(id)
    local heart = card.suit == Card.Heart
    local ctype = card:getTypeString()
    room:obtainCard(to, id, true, fk.ReasonPrey, to, tianxiang.name)
    if to.dead then return end
    if heart then
      local n = data.damage -- preventDamage 会把 data.damage 清零，先记下
      data:preventDamage()
      room:damage{
        from = data.from,
        to = to,
        damage = n,
        damageType = data.damageType,
        card = data.card,
        skillName = tianxiang.name,
      }
    else
      room:addTableMarkIfNeed(to, "@tj201__tianxiang-turn", ctype)
    end
  end,
})

tianxiang:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local mark = player:getTableMark("@tj201__tianxiang-turn")
    if #mark == 0 or not card or not table.contains(mark, card:getTypeString()) then return false end
    local ids = Card:getIdList(card)
    return #ids > 0 and table.every(ids, function(id)
      return table.contains(player:getCardIds("h"), id)
    end)
  end,
})

-- AI：只对敌人发动，且必须展示至少一张♥（〖红颜〗下♠也算♥）：
--   有两张♥就展示两张♥（对方拿哪张都转移伤害）；只有一张♥时，配一张最不值钱的牌，且只在这次伤害后自己体力会不大于 1 时才赌。
--   目标取「由原伤害来源对其造成等量伤害」收益最高的敌人。
local function tianxiangPlan(ai)
  if ai.mem.tj201__tianxiang ~= nil then return ai.mem.tj201__tianxiang end
  local plan = false
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.Damage, true)
  local data = e and e.data
  if data then
    local player = ai.player
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local hearts = table.filter(cards, function(id) return Fk:getCardById(id).suit == Card.Heart end)
    local show
    if #hearts >= 2 then
      show = { hearts[1], hearts[2] }
    elseif #hearts == 1 and player.hp <= data.damage + 1 then
      local other = table.find(cards, function(id) return id ~= hearts[1] end)
      if other then show = { hearts[1], other } end
    end
    if show then
      local best, best_v = nil, 0
      for _, p in ipairs(ai:getEnabledTargets()) do
        if ai:isEnemy(p) then
          local v = ai:getBenefitOfEvents(function(logic)
            logic:damage { from = data.from, to = p, damage = data.damage, damageType = data.damageType,
              card = data.card, skillName = tianxiang.name }
          end)
          if v > best_v then best, best_v = p, v end
        end
      end
      if best then plan = { best, show } end
    end
  end
  ai.mem.tj201__tianxiang = plan
  return plan
end

tianxiang:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local plan = tianxiangPlan(ai)
    if not plan then return nil, 0 end
    return plan[2], 1
  end,
  choose_players = function(self, ai)
    local plan = tianxiangPlan(ai)
    if not plan then return nil, 0 end
    return { plan[1] }, 1
  end,
})

return tianxiang
