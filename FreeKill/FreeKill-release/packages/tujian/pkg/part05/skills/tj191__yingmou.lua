-- 谋周瑜 (tj191__mouzhouyu) / 英谋 (tj191__yingmou)
-- adapted from tenyear/pkg/tenyear_mou/skills/yingmou.lua (FreeKill community package, GPL-3.0); both branches rewritten

local tj191__yingmou = fk.CreateSkill {
  name = "tj191__yingmou",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["tj191__yingmou"] = "英谋",
  [":tj191__yingmou"] = "转换技，①游戏开始时，你可以选择此技能的阴阳状态；②每回合限一次，当你对其他角色使用牌/响应其他角色使用的牌后，你可以选择其中一名目标角色/该角色，阳：你将手牌摸至与其相同，然后视为对其使用一张【火攻】或火【杀】；阴：你观看其手牌并明置其一张牌然后令其展示所有手牌并弃置此牌同色所有牌或失去一点体力且本回合不能使用非同色牌。",

  ["#tj191__yingmou_yang-invoke"] = "英谋（阳）：你可以选择一名角色，将手牌摸至与其相同，然后视为对其使用【火攻】或火【杀】",
  ["#tj191__yingmou_yin-invoke"] = "英谋（阴）：你可以选择一名角色，观看其手牌并明置其中一张，其展示手牌并弃置同色牌或失去体力",
  ["#tj191__yingmou-card"] = "英谋：选择视为对 %dest 使用的牌",
  ["#tj191__yingmou-show"] = "英谋：明置 %dest 的一张手牌",
  ["#tj191__yingmou-choice"] = "英谋：请选择一项（%src 明置了你的 %arg）",
  ["tj191__yingmou_discard"] = "弃置所有%arg手牌",
  ["tj191__yingmou_losehp"] = "失去1点体力，本回合不能使用非%arg牌",
  ["@@tj191__yingmou-inhand"] = "明置",
  ["@tj191__yingmou_color-turn"] = "英谋",

  ["#tj191__yingmou_switch-choice"] = "英谋：你可以选择阴阳状态",
  ["tj191__yingmou_yang"] = "阳",
  ["tj191__yingmou_yin"] = "阴",
}

-- 明置：公共机制（pkg/cards/skills/tj_shown.lua）的标记，可见性由全局规则处理
local SHOWN = "@@tj_shown-inhand"

--- candidates for this trigger
---@return ServerPlayer[]
local function candidates(event, player, data)
  if event == fk.CardUseFinished and not data.responseToEvent then
    return table.filter(data.tos or {}, function(p)
      return p ~= player and not p.dead
    end)
  end
  -- used / played a card in response to another character's card
  local resp = data.responseToEvent
  if resp and resp.from and resp.from ~= player and not resp.from.dead then
    return { resp.from }
  end
  return {}
end

local spec = {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj191__yingmou.name) and
      player:usedSkillTimes(tj191__yingmou.name, Player.HistoryTurn) == 0 and
      #candidates(event, player, data) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local to = room:askToChoosePlayers(player, {
      targets = candidates(event, player, data),
      min_num = 1,
      max_num = 1,
      skill_name = tj191__yingmou.name,
      cancelable = true,
      prompt = "#tj191__yingmou_" .. player:getSwitchSkillState(tj191__yingmou.name, false, true) .. "-invoke",
    })
    if #to > 0 then
      event:setCostData(self, { tos = to })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    -- the engine has already flipped the state; "afterUse = true" gives the state this use belongs to
    if player:getSwitchSkillState(tj191__yingmou.name, true) == fk.SwitchYang then
      local x = to:getHandcardNum() - player:getHandcardNum()
      if x > 0 then
        player:drawCards(x, tj191__yingmou.name)
      end
      if to.dead or player.dead then return end
      local names = table.filter({ "fire_attack", "fire__slash" }, function(name)
        if Fk.all_card_types[name] == nil then return false end
        local card = Fk:cloneCard(name)
        card.skillName = tj191__yingmou.name
        return player:canUseTo(card, to, { bypass_distances = true, bypass_times = true })
      end)
      if #names == 0 then return end
      local name = names[1]
      if #names > 1 then
        name = room:askToChoice(player, {
          choices = names,
          skill_name = tj191__yingmou.name,
          prompt = "#tj191__yingmou-card::" .. to.id,
        })
        if not table.contains(names, name) then name = names[1] end
      end
      room:useVirtualCard(name, nil, player, to, tj191__yingmou.name, true)
    else
      if to:isKongcheng() then return end
      local id = room:askToChooseCard(player, {
        target = to,
        flag = { card_data = { { to.general, to:getCardIds("h") } } },
        skill_name = tj191__yingmou.name,
        prompt = "#tj191__yingmou-show::" .. to.id,
      })
      if not table.contains(to:getCardIds("h"), id) then
        id = to:getCardIds("h")[1]
      end
      local card = Fk:getCardById(id)
      room:setCardMark(card, SHOWN, 1)
      local color = card.color
      to:showCards(to:getCardIds("h"))
      if to.dead then return end
      local color_str = card:getColorString()
      local same = table.filter(to:getCardIds("h"), function(cid)
        return Fk:getCardById(cid).color == color and not to:prohibitDiscard(cid)
      end)
      local discard = "tj191__yingmou_discard:::" .. color_str
      local losehp = "tj191__yingmou_losehp:::" .. color_str
      local choices = { losehp }
      if #same > 0 then
        table.insert(choices, 1, discard)
      end
      local choice = room:askToChoice(to, {
        choices = choices,
        all_choices = { discard, losehp },
        skill_name = tj191__yingmou.name,
        prompt = "#tj191__yingmou-choice:" .. player.id .. "::" .. card:toLogString(),
      })
      if choice == discard and #same > 0 then
        room:throwCard(same, tj191__yingmou.name, to, to)
      else
        room:setPlayerMark(to, "@tj191__yingmou_color-turn", color_str)
        room:loseHp(to, 1, tj191__yingmou.name)
      end
    end
  end,
}

tj191__yingmou:addEffect(fk.CardUseFinished, spec)
tj191__yingmou:addEffect(fk.CardRespondFinished, spec)


-- after choosing to lose hp: cannot use cards of a different colour this turn
tj191__yingmou:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    local mark = player:getMark("@tj191__yingmou_color-turn")
    return card and mark ~= 0 and card:getColorString() ~= mark
  end,
})

tj191__yingmou:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj191__yingmou.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tj191__yingmou_yang", "tj191__yingmou_yin" },
      skill_name = tj191__yingmou.name,
      prompt = "#tj191__yingmou_switch-choice",
    })
    if choice == "tj191__yingmou_yin" then
      room:setPlayerMark(player, MarkEnum.SwithSkillPreName .. tj191__yingmou.name, fk.SwitchYin)
    end
  end,
})

-- AI：只对敌人发动；阳优先选手牌多的（摸得多），阴要求其有手牌
tj191__yingmou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local yang = ai.player:getSwitchSkillState(self.skill_name, false) == fk.SwitchYang
    local best, n = nil, -1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (yang or not p:isKongcheng()) and p:getHandcardNum() > n then
        best, n = p, p:getHandcardNum()
      end
    end
    if not best then return {}, 0 end
    return { best }, 1
  end,
})

-- 选项：开局选阳；视为牌选火【杀】；被阴打中时同色牌 ≤2 张或体力 ≤1 就弃牌，否则失去体力
tj191__yingmou:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj191__yingmou_yang") then return { "tj191__yingmou_yang" }, 1 end
    if table.contains(choices, "fire__slash") then return { "fire__slash" }, 1 end
    local discard = table.find(choices, function(c) return c:startsWith("tj191__yingmou_discard") end)
    local lose = table.find(choices, function(c) return c:startsWith("tj191__yingmou_losehp") end)
    if discard and lose then
      local color = discard:split(":::")[2]
      local n = #table.filter(ai.player:getCardIds("h"), function(id)
        return Fk:getCardById(id):getColorString() == color
      end)
      if n <= 2 or ai.player.hp <= 1 then return { discard }, 1 end
      return { lose }, 1
    end
    return { choices[1] }, 0
  end,
})

return tj191__yingmou
