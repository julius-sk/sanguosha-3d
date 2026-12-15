-- General: tj128__guanping (关平)  Skill: tj128__longyin (龙吟)
-- original (the Slash branch follows tenyear/tenyear_ex/skills/longyin.lua)
local longyin = fk.CreateSkill{
  name = "tj128__longyin",
}

Fk:loadTranslationTable{
  ["tj128__longyin"] = "龙吟",
  [":tj128__longyin"] = "当一名角色使用基本牌时，你可以打出一张同名牌或重铸一张相同花色的牌，然后执行以下效果。杀：此杀不计入次数且可以指定一个额外目标；闪：被杀角色摸一张牌，且弃置出杀角色一张牌；酒：其下一张伤害牌伤害+1且不可响应；桃，你与其获得一点护甲且你回复一点体力。然后若该角色体力值与你相同，你摸一张牌然后重铸一张牌。若你打出的同名牌与该基本牌点数相同，“竭忠”视为未发动过。",

  ["#tj128__longyin-invoke"] = "龙吟：%dest 使用了%arg，你可以打出一张同名牌或重铸一张相同花色的牌",
  ["tj128__longyin_response"] = "打出此牌",
  ["tj128__longyin_recast"] = "重铸此牌",
  ["#tj128__longyin-target"] = "龙吟：你可以为此%arg指定一个额外目标",
  ["#tj128__longyin-recast"] = "龙吟：请重铸一张牌",
  ["@@tj128__longyin_jiu"] = "龙吟 伤害+1",
}

local function canResponse(player, id, use_card)
  local card = Fk:getCardById(id)
  return table.contains(player:getCardIds("h"), id) and card.trueName == use_card.trueName and
    not player:prohibitResponse(card)
end

local function canRecast(player, id, use_card)
  local card = Fk:getCardById(id)
  return use_card.suit ~= Card.NoSuit and card.suit == use_card.suit
end

longyin:addEffect(fk.CardUsing, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(longyin.name) and data.card.type == Card.TypeBasic and
      table.find(player:getCardIds("he"), function(id)
        return canResponse(player, id, data.card) or canRecast(player, id, data.card)
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = table.filter(player:getCardIds("he"), function(id)
      return canResponse(player, id, data.card) or canRecast(player, id, data.card)
    end)
    local cards = room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = longyin.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj128__longyin-invoke::" .. target.id .. ":" .. data.card:toLogString(),
      cancelable = true,
    })
    if #cards == 0 then return false end
    local id = cards[1]
    local choices = {}
    if canResponse(player, id, data.card) then
      table.insert(choices, "tj128__longyin_response")
    end
    if canRecast(player, id, data.card) then
      table.insert(choices, "tj128__longyin_recast")
    end
    if #choices == 0 then return false end
    local choice = choices[1]
    if #choices > 1 then
      choice = room:askToChoice(player, {
        choices = choices,
        skill_name = longyin.name,
      })
      if not table.contains(choices, choice) then choice = choices[1] end
    end
    event:setCostData(self, { tos = { target }, cards = cards, choice = choice })
    return true
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    local id = cost.cards[1]
    local same_number = false
    if cost.choice == "tj128__longyin_response" then
      local card = Fk:getCardById(id)
      same_number = card.number == data.card.number
      room:responseCard{
        from = player,
        card = card,
      }
    else
      room:recastCard({ id }, player, longyin.name)
    end

    local name = data.card.trueName
    if name == "slash" then
      if not data.extraUse then
        target:addCardUseHistory(data.card.trueName, -1)
        data.extraUse = true
      end
      if not target.dead then
        local targets = data:getExtraTargets({ bypass_distances = false })
        if #targets > 0 then
          local tos = room:askToChoosePlayers(target, {
            min_num = 1,
            max_num = 1,
            targets = targets,
            skill_name = longyin.name,
            prompt = "#tj128__longyin-target:::" .. data.card:toLogString(),
            cancelable = true,
          })
          if #tos > 0 then
            data:addTarget(tos[1])
            room:sendLog{
              type = "#AddTargetsBySkill",
              from = target.id,
              to = { tos[1].id },
              arg = longyin.name,
              arg2 = data.card:toLogString(),
            }
          end
        end
      end
    elseif name == "jink" then
      if not target.dead then
        target:drawCards(1, longyin.name)
      end
      local from = data.responseToEvent and data.responseToEvent.from
      if from and not from.dead and not from:isNude() and not target.dead then
        if from == target then
          room:askToDiscard(target, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = longyin.name,
            cancelable = false,
          })
        else
          local cid = room:askToChooseCard(target, {
            target = from,
            flag = "he",
            skill_name = longyin.name,
          })
          room:throwCard(cid, longyin.name, from, target)
        end
      end
    elseif name == "analeptic" then
      if not target.dead then
        room:setPlayerMark(target, "@@tj128__longyin_jiu", 1)
      end
    elseif name == "peach" then
      if not player.dead then
        room:changeShield(player, 1)
      end
      if target ~= player and not target.dead then
        room:changeShield(target, 1)
      end
      if not player.dead and player:isWounded() then
        room:recover{
          who = player,
          num = 1,
          recoverBy = player,
          skillName = longyin.name,
        }
      end
    end

    if not player.dead and not target.dead and target.hp == player.hp then
      player:drawCards(1, longyin.name)
      if not player.dead and not player:isNude() then
        local cards = room:askToCards(player, {
          min_num = 1,
          max_num = 1,
          include_equip = true,
          skill_name = longyin.name,
          prompt = "#tj128__longyin-recast",
          cancelable = false,
        })
        if #cards == 0 then
          cards = { player:getCardIds("he")[1] }
        end
        room:recastCard(cards, player, longyin.name)
      end
    end
    if same_number and not player.dead then
      player:setSkillUseHistory("tj128__jiezhong", 0, Player.HistoryGame)
    end
  end,
})

-- "酒" branch: the next damage card of that player deals +1 damage and cannot be responded to
longyin:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj128__longyin_jiu") > 0 and data.card.is_damage_card
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "@@tj128__longyin_jiu", 0)
    data.additionalDamage = (data.additionalDamage or 0) + 1
    data.disresponsiveList = table.simpleClone(room.players)
  end,
})

-- AI (batch3): only for friends' (incl. own) basic cards; prefer recasting a same-suit card (no card loss); answer with a
-- same-name same-number card when that would reset an already used 竭忠. Extra slash target: an enemy.
local longyinPlan = {}
longyin:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    local prompt = ai.data[2] or ""
    if not prompt:startsWith("#tj128__longyin-invoke") then return { cards[1] }, 0 end
    local target = ai.room:getPlayerById(tonumber(prompt:split(":")[3]) or -1)
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = use and use.data.card
    if not (target and card and ai:isFriend(target)) then return {}, 0 end
    local reset = ai.player:usedSkillTimes("tj128__jiezhong", Player.HistoryGame) > 0
    for _, id in ipairs(cards) do
      local c = Fk:getCardById(id)
      if reset and c.trueName == card.trueName and c.number == card.number and
        table.contains(ai.player:getCardIds("h"), id) then
        longyinPlan[ai.player.id] = "tj128__longyin_response"
        return { id }, 1
      end
    end
    for _, id in ipairs(cards) do
      if card.suit ~= Card.NoSuit and Fk:getCardById(id).suit == card.suit then
        longyinPlan[ai.player.id] = "tj128__longyin_recast"
        return { id }, 1
      end
    end
    return {}, 0
  end,
})
longyin:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local want = longyinPlan[ai.player.id] or "tj128__longyin_recast"
    if table.contains(ai.data[1], want) then return { want }, 1 end
    return { ai.data[1][1] }, 0
  end,
})
longyin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    return ai:askToChoosePlayers {
      targets = ai:getEnabledTargets(),
      min_num = 0, max_num = 1,
      skill_name = self.skill_name,
      benefit_func = function(logic, p)
        logic:damage { from = ai.player, to = p, damage = 1, skillName = self.skill_name }
      end,
    }
  end,
})

return longyin
