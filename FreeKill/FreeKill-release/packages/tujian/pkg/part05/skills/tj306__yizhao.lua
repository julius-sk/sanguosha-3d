-- 伏完 (tj306__fuwan) / 衣诏 (tj306__yizhao)
-- original

local tj306__yizhao = fk.CreateSkill {
  name = "tj306__yizhao",
  derived_piles = "tj306__yizhao",
}

Fk:loadTranslationTable{
  ["tj306__yizhao"] = "衣诏",
  [":tj306__yizhao"] = "每轮开始时，你可以摸三张并选择三张牌扣置于你的武将牌上，当一名角色使用一张与你扣置的牌类型相同的牌后，你可以将该扣置的牌当作一张任意副类别的【杀】对其使用之。若此【杀】造成伤害你可以令\"谋溃\"选项中的一个数字+1。",

  ["#tj306__yizhao-invoke"] = "衣诏：你可以摸三张牌，然后将三张牌扣置于武将牌上",
  ["#tj306__yizhao-put"] = "衣诏：选择三张牌扣置于武将牌上",
  ["#tj306__yizhao-use"] = "衣诏：你可以将一张同类型的扣置牌当任意一种【杀】对 %dest 使用",
  ["#tj306__yizhao-slash"] = "衣诏：选择对 %dest 使用的【杀】",
  ["#tj306__yizhao-add"] = "衣诏：你可以令“谋溃”选项中的一个数字+1",
  ["tj306__yizhao_add_draw"] = "“摸牌数”+1",
  ["tj306__yizhao_add_discard"] = "“弃置牌数”+1",
}

tj306__yizhao:addEffect(fk.RoundStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj306__yizhao.name)
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = tj306__yizhao.name,
      prompt = "#tj306__yizhao-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3, tj306__yizhao.name)
    if player.dead or player:isNude() then return end
    local n = math.min(3, #player:getCardIds("he"))
    local cards = room:askToCards(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = tj306__yizhao.name,
      prompt = "#tj306__yizhao-put",
      cancelable = false,
    })
    if #cards > 0 then
      player:addToPile(tj306__yizhao.name, cards, false, tj306__yizhao.name, player, player)
    end
  end,
})

-- slash names the player could use on the target with the given pile card as subcard
local function usableSlashNames(player, to, id)
  local names = {}
  for _, name in ipairs(Fk:getAllCardNames("b")) do
    if Fk.all_card_types[name] and Fk.all_card_types[name].trueName == "slash" then
      local card = Fk:cloneCard(name, nil, nil, tj306__yizhao.name, { id })
      if not player:prohibitUse(card) and not player:isProhibited(to, card) then
        table.insert(names, name)
      end
    end
  end
  return names
end

tj306__yizhao:addEffect(fk.CardUseFinished, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj306__yizhao.name) and target ~= player and not target.dead and
      table.find(player:getPile(tj306__yizhao.name), function(id)
        return Fk:getCardById(id).type == data.card.type and #usableSlashNames(player, target, id) > 0
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(player:getPile(tj306__yizhao.name), function(id)
      return Fk:getCardById(id).type == data.card.type and #usableSlashNames(player, target, id) > 0
    end)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = tj306__yizhao.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj306__yizhao-use::" .. target.id,
      cancelable = true,
      expand_pile = tj306__yizhao.name,
    })
    if #cards == 1 then
      local names = usableSlashNames(player, target, cards[1])
      local name = names[1]
      if #names > 1 then
        name = room:askToChoice(player, {
          choices = names,
          skill_name = tj306__yizhao.name,
          prompt = "#tj306__yizhao-slash::" .. target.id,
        })
      end
      event:setCostData(self, { tos = { target }, cards = cards, choice = name })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local card = Fk:cloneCard(dat.choice, nil, nil, tj306__yizhao.name, dat.cards)
    local use = {
      from = player,
      tos = { target },
      card = card,
      extraUse = true,
    }
    room:useCard(use)
    if use.damageDealt and not player.dead and player:hasSkill("tj306__moukui", true) then
      local choice = room:askToChoice(player, {
        choices = { "tj306__yizhao_add_draw", "tj306__yizhao_add_discard", "Cancel" },
        skill_name = tj306__yizhao.name,
        prompt = "#tj306__yizhao-add",
      })
      if choice == "tj306__yizhao_add_draw" then
        room:addPlayerMark(player, "tj306__moukui_draw", 1)
      elseif choice == "tj306__yizhao_add_discard" then
        room:addPlayerMark(player, "tj306__moukui_discard", 1)
      end
    end
  end,
})

-- AI: always take the round-start draw; bury one card of each type (cheapest first) so more uses match;
-- slash only enemies; prefer elemental slashes; alternate the 谋溃 upgrade
tj306__yizhao:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

tj306__yizhao:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local prompt = ai.data[2] or ""
    local cards = ai:getEnabledCards()
    if prompt:startsWith("#tj306__yizhao-use") then
      local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
      if to and ai:isEnemy(to) and #cards > 0 then return { cards[1] }, 1 end
      return {}, 0
    end
    ai:sortCards(cards, "keep_value")
    local pick, types = {}, {}
    for _, id in ipairs(cards) do
      local t = Fk:getCardById(id).type
      if #pick < data.num and not types[t] then types[t] = true table.insert(pick, id) end
    end
    for _, id in ipairs(cards) do
      if #pick < data.min_num and not table.contains(pick, id) then table.insert(pick, id) end
    end
    return pick, 1
  end,
})

tj306__yizhao:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj306__yizhao_add_draw") then
      if ai.player:getMark("tj306__moukui_draw") <= ai.player:getMark("tj306__moukui_discard") then
        return { "tj306__yizhao_add_draw" }, 1
      end
      return { "tj306__yizhao_add_discard" }, 1
    end
    for _, name in ipairs({ "thunder__slash", "fire__slash" }) do
      if table.contains(choices, name) then return { name }, 1 end
    end
    return { choices[1] }, 1
  end,
})

return tj306__yizhao
