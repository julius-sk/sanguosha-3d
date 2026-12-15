-- General: 谋太史慈 (tj203__moutaishici) / Skill: 笃烈 (tj203__dulie)
-- original（图鉴牌面与各服官方「笃烈」都不同；把武将牌上的牌当牌使用的写法参考 ol/pkg/ol_ex/skills/jixi.lua, GPL-3.0）
-- 取舍：
--   * 「烈」背面朝上（别人看不到）。每名被选的角色按行动顺序各挑一张（只能按第几张挑）并观看。
--   * 猜的是你放完「烈」之后剩下的手牌里有没有【杀】（按真名，火/雷【杀】都算）。
--   * 猜对的按行动顺序各随机获得一张「烈」，「烈」拿完就没有了。
--   * 猜错的：你弃置其一张牌；本回合你使用基本牌或普通锦囊牌时可以额外指定其为目标（无距离限制，仍须是合法目标）。
--   * 「不同副类别的【杀】」= 牌名各不相同的【杀】（普通、火、雷……）：同一批「烈」里每种【杀】只能转化一次，
--     再次发动本技能放了新的「烈」后重新计。只能使用，不能打出。
local dulie = fk.CreateSkill {
  name = "tj203__dulie",
}

Fk:loadTranslationTable{
  ["tj203__dulie"] = "笃烈",
  [":tj203__dulie"] = "出牌阶段限一次，你可以将最多体力上限张牌扣置于你的武将牌上，称为“烈”，然后选择等量其他角色依次选择观看其中一张“烈”，这些角色同时猜测你剩余手牌中有没有【杀】，若其猜对，其随机获得你一张“烈”，若其猜错，你弃置其一张牌且本回合使用牌可以额外指定其为目标。你可以将这些“烈”当无次数限制的不同副类别的【杀】使用。",

  ["$tj203__lie"] = "烈",
  ["#tj203__dulie"] = "笃烈：将至多%arg张牌扣置为“烈”，并选择等量其他角色来猜你剩余手牌里有没有【杀】",
  ["#tj203__dulie-slash"] = "笃烈：将一张“烈”当一种没用过的【杀】使用（无次数限制）",
  ["#tj203__dulie-pick"] = "笃烈：选择观看 %src 的第几张“烈”",
  ["#tj203__dulie-view"] = "笃烈：%src 的一张“烈”",
  ["#tj203__dulie-guess"] = "笃烈：猜测 %src 剩余的手牌中有没有【杀】",
  ["tj203__dulie_has"] = "有【杀】",
  ["tj203__dulie_none"] = "没有【杀】",
  ["#tj203__dulie_result"] = "%from 猜测 %to 的手牌中%arg，猜%arg2",
  ["tj203__dulie_right"] = "对了",
  ["tj203__dulie_wrong"] = "错了",
  ["#tj203__dulie-discard"] = "笃烈：弃置 %dest 一张牌",
  ["#tj203__dulie-extra"] = "笃烈：你可以为%arg额外指定猜错的角色为目标",
  ["@@tj203__dulie-turn"] = "笃烈",
}

local PILE = "$tj203__lie"
local USED = "tj203__dulie_names"       -- 这一批「烈」已经转化过的【杀】牌名
local EXTRA = "tj203__dulie_extra-turn" -- 本回合可额外指定为目标的角色 id

dulie:addEffect("active", {
  anim_type = "control",
  prompt = function(self, player)
    return "#tj203__dulie:::" .. player.maxHp
  end,
  min_card_num = 1,
  max_card_num = function(self, player)
    return player.maxHp
  end,
  min_target_num = 1,
  max_target_num = function(self, player)
    return player.maxHp
  end,
  can_use = function(self, player)
    return player:usedEffectTimes(self.name, Player.HistoryPhase) == 0 and not player:isNude()
  end,
  card_filter = function(self, player, to_select, selected)
    return #selected < player.maxHp
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return to_select ~= player and #selected < #selected_cards
  end,
  feasible = function(self, player, selected, selected_cards)
    return #selected_cards > 0 and #selected == #selected_cards
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local tos = table.simpleClone(effect.tos)
    room:sortByAction(tos)
    room:setPlayerMark(player, USED, 0)
    player:addToPile(PILE, effect.cards, false, dulie.name)
    if player.dead then return end
    -- 依次选择观看其中一张
    for _, p in ipairs(tos) do
      local lie = player:getPile(PILE)
      if #lie == 0 or player.dead then break end
      if not p.dead then
        local choices = {}
        for i = 1, #lie do table.insert(choices, tostring(i)) end
        local c = room:askToChoice(p, {
          choices = choices,
          skill_name = dulie.name,
          prompt = "#tj203__dulie-pick:" .. player.id,
        })
        local id = lie[tonumber(c) or 1] or lie[1]
        room:viewCards(p, { cards = { id }, skill_name = dulie.name, prompt = "#tj203__dulie-view:" .. player.id })
      end
    end
    local guessers = table.filter(tos, function(p) return not p.dead end)
    if #guessers == 0 or player.dead then return end
    local result = room:askToJointChoice(player, {
      players = guessers,
      choices = { "tj203__dulie_has", "tj203__dulie_none" },
      skill_name = dulie.name,
      prompt = "#tj203__dulie-guess:" .. player.id,
    })
    local has = table.find(player:getCardIds("h"), function(id)
      return Fk:getCardById(id).trueName == "slash"
    end) ~= nil
    for _, p in ipairs(guessers) do
      local guess = result[p] or "tj203__dulie_has"
      local right = (guess == "tj203__dulie_has") == has
      room:sendLog{
        type = "#tj203__dulie_result",
        from = p.id,
        to = { player.id },
        arg = guess,
        arg2 = right and "tj203__dulie_right" or "tj203__dulie_wrong",
        toast = true,
      }
      if p.dead or player.dead then
        -- 跳过
      elseif right then
        local lie = player:getPile(PILE)
        if #lie > 0 then
          room:obtainCard(p, table.random(lie), false, fk.ReasonPrey, p, dulie.name)
        end
      else
        if not p:isNude() then
          local id = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = dulie.name,
            prompt = "#tj203__dulie-discard::" .. p.id,
          })
          room:throwCard(id, dulie.name, p, player)
        end
        if not player.dead and not p.dead then
          room:addTableMarkIfNeed(player, EXTRA, p.id)
          room:setPlayerMark(p, "@@tj203__dulie-turn", 1)
        end
      end
    end
  end,
})

-- 「将烈当【杀】使用」是第二个主动效果，引擎规定一个技能只能有一个 active / viewas 效果，
-- 所以拆成附属技能 tj203__dulie&（获得本技能时一并获得，失去时一并失去）。
dulie:addAcquireEffect(function(self, player)
  player.room:handleAddLoseSkills(player, "tj203__dulie&", nil, false, true)
end)
dulie:addLoseEffect(function(self, player)
  player.room:handleAddLoseSkills(player, "-tj203__dulie&", nil, false, true)
end)

-- 本回合使用牌可以额外指定猜错的角色为目标
dulie:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if target == player and #player:getTableMark(EXTRA) > 0 and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) then
      local marked = player:getTableMark(EXTRA)
      return table.find(data:getExtraTargets({ bypass_distances = true }), function(p)
        return table.contains(marked, p.id)
      end) ~= nil
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local marked = player:getTableMark(EXTRA)
    local targets = table.filter(data:getExtraTargets({ bypass_distances = true }), function(p)
      return table.contains(marked, p.id)
    end)
    local tos = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = #targets,
      prompt = "#tj203__dulie-extra:::" .. data.card:toLogString(),
      skill_name = dulie.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    for _, p in ipairs(event:getCostData(self).tos) do
      data:addTarget(p)
    end
  end,
})

-- AI（出牌阶段）：把最不值钱的 k 张牌（不用【桃】）扣作“烈”，选 k 名敌人猜（k ≤ 2，且不超过敌人数）。
dulie:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then -- 额外目标的选人
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "PlayCard" then return nil end
    local enemies = table.filter(ai.room:getOtherPlayers(ai.player, false), function(p) return ai:isEnemy(p) end)
    local cards = table.filter(ai:getEnabledCards(), function(id) return Fk:getCardById(id).trueName ~= "peach" end)
    ai:sortCards(cards, "keep_value")
    local k = math.min(2, #enemies, #cards, ai.player.maxHp)
    if k == 0 then return nil end
    return { table.slice(cards, 1, k + 1), table.slice(enemies, 1, k + 1) }, 40 -- 可选目标数取决于已选牌数，所以不走 getEnabledTargets
  end,
})
-- 被选中猜测的角色：选看哪张“烈”随意（第一张）；猜测时，对方手牌 ≥ 3 张就猜「有【杀】」。
dulie:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj203__dulie_has") then
      local from = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[2]) or 0)
      return { (from and from:getHandcardNum() >= 3) and "tj203__dulie_has" or "tj203__dulie_none" }, 1
    end
    return { choices[1] }, 0
  end,
})
-- 本回合可额外指定猜错的角色为目标：伤害牌只加敌人，其他牌不加。
dulie:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    if not (e and e.data.card.is_damage_card) then return {}, 0 end
    local tos = table.filter(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    return tos, #tos > 0 and 1 or 0
  end,
})

return dulie
