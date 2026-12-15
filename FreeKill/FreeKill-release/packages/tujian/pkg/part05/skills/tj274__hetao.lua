-- General: 界袁绍 (tj274__jieyuanshao) / Skill: 合讨
-- 原创实现。判断：任何角色使用的牌都可以；弃置的牌颜色须与此牌相同（无色牌不能发动）；
-- 选中的目标结算两次（额外结算一次），其余目标无效。
local hetao = fk.CreateSkill {
  name = "tj274__hetao",
}

Fk:loadTranslationTable{
  ["tj274__hetao"] = "合讨",
  [":tj274__hetao"] = "当有角色使用牌指定大于一个目标后，你可以弃置一张与此牌颜色相同的牌，令此牌仅对其中一个目标生效两次，对其余目标无效。",

  ["#tj274__hetao-invoke"] = "合讨：你可以弃置一张%arg牌，令%arg2仅对一个目标生效两次",
}

hetao:addEffect(fk.TargetSpecified, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(hetao.name) or not data.firstTarget then return false end
    local color = data.card.color
    return color ~= Card.NoColor and #data.use.tos > 1 and
      table.find(player:getCardIds("he"), function(id)
        return Fk:getCardById(id).color == color and not player:prohibitDiscard(id)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local color = data.card:getColorString()
    local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = data.use.tos,
      pattern = ".|.|" .. color,
      skill_name = hetao.name,
      prompt = "#tj274__hetao-invoke:::" .. color .. ":" .. data.card:toLogString(),
      cancelable = true,
      will_throw = true,
    })
    if #tos == 1 and #cards == 1 then
      event:setCostData(self, { tos = tos, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    room:throwCard(dat.cards, hetao.name, player, player)
    local keep = dat.tos[1]
    data.use.nullifiedTargets = data.use.nullifiedTargets or {}
    for _, p in ipairs(data.use.tos) do
      if p ~= keep then table.insertIfNeed(data.use.nullifiedTargets, p) end
    end
    data.use.additionalEffect = (data.use.additionalEffect or 0) + 1
  end,
})

-- AI：伤害牌（万箭、南蛮、多目标杀等）同时指定了队友和敌人时，只留体力最低的敌人（队友全免）；
-- 有益牌（桃园、五谷等）同时指定了敌我时，只留体力最低的队友。弃最不值钱的同色牌。
local function hetaoPlan(ai)
  if ai.mem.tj274_hetao ~= nil then return ai.mem.tj274_hetao end
  local plan = false
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
  local card = e and e.data.card
  local targets = ai:getEnabledTargets()
  local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
  ai:sortCards(cards, "keep_value")
  if card and #cards > 0 then
    local friends = table.filter(targets, function(p) return ai:isFriend(p) end)
    local enemies = table.filter(targets, function(p) return ai:isEnemy(p) end)
    local harmful = card.is_damage_card or card.trueName == "dismantlement" or card.trueName == "snatch"
    local keep_side = harmful and enemies or friends
    local other = harmful and friends or enemies
    if #keep_side > 0 and #other > 0 and #other >= #keep_side - 1 then
      table.sort(keep_side, function(a, b) return a.hp < b.hp end)
      plan = { keep_side[1], { cards[1] } }
    end
  end
  ai.mem.tj274_hetao = plan
  return plan
end

hetao:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local r = hetaoPlan(ai)
    if not r then return nil, 0 end
    return r[2], 1
  end,
  choose_players = function(self, ai)
    local r = hetaoPlan(ai)
    if not r then return nil, 0 end
    return { r[1] }, 1
  end,
})

return hetao
