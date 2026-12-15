-- General: 笮融 (tj343__zerong)
-- Skill: 佛宗 (tj343__fuzong)
-- adapted from tenyear/pkg/tenyear_huicui/skills/fozong.lua (GPL-3.0)
local fuzong = fk.CreateSkill {
  name = "tj343__fuzong",
  derived_piles = "tj343__fuzong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj343__fuzong"] = "佛宗",
  [":tj343__fuzong"] = "锁定技，出牌阶段开始时，若你的手牌数大于7，你将X张手牌扣置于你的武将牌上（X为你的手牌数减7），然后若武将牌上的牌数不小于7或当你死亡时，你亮出这些牌并选择一项：1.对一名本局游戏对你造成伤害最多的其他角色使用其中的伤害牌；2.令一名本局游戏让你回复最多体力的其他角色获得其中的非伤害牌。",

  ["#tj343__fuzong-ask"] = "佛宗：将 %arg 张手牌置于武将牌上",
  ["tj343__fuzong_use"] = "对本局对你造成伤害最多的一名其他角色使用其中的伤害牌",
  ["tj343__fuzong_give"] = "令本局让你回复体力最多的一名其他角色获得其中的非伤害牌",
  ["#tj343__fuzong-use"] = "佛宗：选择对其使用伤害牌的角色",
  ["#tj343__fuzong-give"] = "佛宗：选择获得非伤害牌的角色",
}

-- other alive players with the highest (positive) recorded amount
local function topPlayers(player, mark)
  local record = player:getTableMark(mark)
  local max, ret = 0, {}
  for _, p in ipairs(player.room:getOtherPlayers(player, false)) do
    local n = record[tostring(p.id)] or 0
    if n > max then
      max = n
      ret = { p }
    elseif n == max and n > 0 then
      table.insert(ret, p)
    end
  end
  return ret
end

local function resolveFuzong(player)
  local room = player.room
  local cards = table.simpleClone(player:getPile("tj343__fuzong"))
  if #cards == 0 then return end
  room:showCards(cards, player)
  local attackers = topPlayers(player, "tj343__fuzong_damage")
  local healers = topPlayers(player, "tj343__fuzong_recover")
  local all_choices = { "tj343__fuzong_use", "tj343__fuzong_give" }
  local choices = {}
  if #attackers > 0 then table.insert(choices, all_choices[1]) end
  if #healers > 0 then table.insert(choices, all_choices[2]) end
  if #choices == 0 then return end
  local choice = room:askToChoice(player, {
    choices = choices,
    all_choices = all_choices,
    skill_name = fuzong.name,
  })
  if choice == "tj343__fuzong_use" then
    local to = attackers[1]
    if #attackers > 1 then
      to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = attackers,
        skill_name = fuzong.name,
        prompt = "#tj343__fuzong-use",
        cancelable = false,
      })[1] or attackers[1]
    end
    for _, id in ipairs(cards) do
      if to.dead then break end
      local card = Fk:getCardById(id)
      if card.is_damage_card and table.contains(player:getPile("tj343__fuzong"), id) and
        not player:prohibitUse(card) and not player:isProhibited(to, card) then
        room:useCard{
          from = player,
          tos = { to },
          card = card,
          extraUse = true,
        }
      end
    end
  else
    local to = healers[1]
    if #healers > 1 then
      to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = healers,
        skill_name = fuzong.name,
        prompt = "#tj343__fuzong-give",
        cancelable = false,
      })[1] or healers[1]
    end
    local get = table.filter(cards, function (id)
      return not Fk:getCardById(id).is_damage_card
    end)
    if #get > 0 then
      room:obtainCard(to, get, true, fk.ReasonJustMove, to, fuzong.name)
    end
  end
end

fuzong:addEffect(fk.EventPhaseStart, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuzong.name) and player.phase == Player.Play and
      player:getHandcardNum() > 7
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = player:getHandcardNum() - 7
    local cards = room:askToCards(player, {
      skill_name = fuzong.name,
      min_num = n,
      max_num = n,
      include_equip = false,
      prompt = "#tj343__fuzong-ask:::" .. n,
      cancelable = false,
    })
    if #cards == 0 then return end
    player:addToPile(fuzong.name, cards, false, fuzong.name, player)
    if player.dead or #player:getPile(fuzong.name) < 7 then return end
    resolveFuzong(player)
  end,
})

fuzong:addEffect(fk.Death, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuzong.name, false, true) and
      #player:getPile(fuzong.name) > 0
  end,
  on_use = function(self, event, target, player, data)
    resolveFuzong(player)
  end,
})

-- records: damage dealt to you / hp recovered thanks to others, over the whole game
fuzong:addEffect(fk.Damaged, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuzong.name, true) and data.from and data.from ~= player
  end,
  on_refresh = function(self, event, target, player, data)
    local record = player:getTableMark("tj343__fuzong_damage")
    local key = tostring(data.from.id)
    record[key] = (record[key] or 0) + data.damage
    player.room:setPlayerMark(player, "tj343__fuzong_damage", record)
  end,
})

fuzong:addEffect(fk.HpRecover, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:hasSkill(fuzong.name, true) and data.recoverBy and data.recoverBy ~= player
  end,
  on_refresh = function(self, event, target, player, data)
    local record = player:getTableMark("tj343__fuzong_recover")
    local key = tostring(data.recoverBy.id)
    record[key] = (record[key] or 0) + data.num
    player.room:setPlayerMark(player, "tj343__fuzong_recover", record)
  end,
})

-- AI（锁定技内部选择）：扣置最不值钱的手牌；结算时伤害牌打敌人、非伤害牌给友方
fuzong:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, data.min_num + 1), 0
  end,
})
fuzong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local player = ai.player
    local function score(mark)
      local record, max, s = player:getTableMark(mark), 0, 0
      for _, p in ipairs(ai.room:getOtherPlayers(player, false)) do
        local n = record[tostring(p.id)] or 0
        if n > max then max, s = n, 0 end
        if n == max and n > 0 then
          if mark == "tj343__fuzong_damage" then s = s + (ai:isEnemy(p) and 1 or -1)
          else s = s + (ai:isFriend(p) and 1 or -1) end
        end
      end
      return s
    end
    local use = table.contains(choices, "tj343__fuzong_use") and score("tj343__fuzong_damage") or -99
    local give = table.contains(choices, "tj343__fuzong_give") and score("tj343__fuzong_recover") or -99
    if use >= give and use > -99 then return { "tj343__fuzong_use" }, 1 end
    if give > -99 then return { "tj343__fuzong_give" }, 1 end
    return { choices[1] }, 0
  end,
})
fuzong:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local want_enemy = (ai.data[2] or ""):startsWith("#tj343__fuzong-use")
    local targets = ai:getEnabledTargets()
    for _, p in ipairs(targets) do
      if (want_enemy and ai:isEnemy(p)) or (not want_enemy and ai:isFriend(p)) then return { p }, 1 end
    end
    return { targets[1] }, 0
  end,
})

return fuzong
