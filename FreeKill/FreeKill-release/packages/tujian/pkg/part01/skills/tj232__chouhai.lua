-- General: tj232__jiesunhao (界孙皓)  Skill: tj232__chouhai (仇海)
-- 按用户 2026-12-11 的指示，照十周年孙峻「备诛」的设计实现：
-- adapted from tenyear/pkg/tenyear_huicui/skills/beizhu.lua (GPL-3.0)，只改了名字和描述。

local beizhu = fk.CreateSkill{
  name = "tj232__chouhai",
  dynamic_desc = function (self, player, lang)
    if player:getMark("tj232__chouhai1") ~= 0 then
      local ret = "tj232__chouhai_inner"
      for i = 1, 3 do
        local str = Fk:translate(player:getMark("tj232__chouhai"..i), lang)
        str = string.gsub(str, "%%arg", i)
        ret = ret..":"..str
      end
      return ret
    end
  end,
}

Fk:loadTranslationTable{
  ["tj232__chouhai"] = "仇海",
  [":tj232__chouhai"] = "每回合结束时，若你本回合此前满足以下至少一项，你可执行与这些项相邻的一项，然后你令一名角色执行剩余的另一项："..
  "1.至少受到1点伤害；2.至少弃置2张牌；3.至少摸3张牌。你的回合开始时，你可以交换两个相邻的选项且选项里的数字改为此项序号数。",

  [":tj232__chouhai_inner"] = "每回合结束时，若你本回合满足过以下一项，你可以执行与之相邻的一项，然后令一名角色执行剩余的一项："..
  "1.至少{1}；2.至少{2}；3.至少{3}。你的回合开始时，你可以交换两个相邻的选项。",

  ["#tj232__chouhai-invoke"] = "仇海：你可以选择执行一项，然后令一名角色执行剩余的一项",
  ["tj232__chouhai_damage"] = "受到%arg点伤害",
  ["tj232__chouhai_discard"] = "弃置%arg张牌",
  ["tj232__chouhai_draw"] = "摸%arg张牌",
  ["#tj232__chouhai-choose"] = "仇海：选择一名角色，令其执行效果",
  ["#tj232__chouhai-swap"] = "仇海：你可以交换两个相邻选项",
  ["tj232__chouhai_swap"] = "%arg和%arg2",

}

local function beizhuChoices(player)
  local room = player.room
  local choices = {}
  for i = 1, 3 do
    local n = 0
    if player:getMark("tj232__chouhai"..i) == "tj232__chouhai_damage" then
      room.logic:getActualDamageEvents(1, function (e)
        if e.data.to == player then
          n = n + e.data.damage
          if n >= i then
            return true
          end
        end
      end, Player.HistoryTurn)
    elseif player:getMark("tj232__chouhai"..i) == "tj232__chouhai_discard" then
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.from == player and move.moveReason == fk.ReasonDiscard then
            for _, info in ipairs(move.moveInfo) do
              if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
                n = n + 1
                if n >= i then
                  return true
                end
              end
            end
          end
        end
      end, Player.HistoryTurn)
    elseif player:getMark("tj232__chouhai"..i) == "tj232__chouhai_draw" then
      room.logic:getEventsOfScope(GameEvent.MoveCards, 1, function(e)
        for _, move in ipairs(e.data) do
          if move.to == player and move.moveReason == fk.ReasonDraw and move.toArea == Card.PlayerHand then
            n = n + #move.moveInfo
            if n >= i then
              return true
            end
          end
        end
      end, Player.HistoryTurn)
    end
    if n >= i then
      if i == 2 then
        table.insertIfNeed(choices, player:getMark("tj232__chouhai1")..":::"..1)
        table.insertIfNeed(choices, player:getMark("tj232__chouhai3")..":::"..3)
      else
        table.insertIfNeed(choices, player:getMark("tj232__chouhai2")..":::"..2)
      end
    end
  end
  return choices
end

local function beizhuEffect(player, choice)
  local room = player.room
  local n = tonumber(choice:split(":")[4])  ---@cast n integer
  if choice:startsWith("tj232__chouhai_damage") then
    room:damage{
      to = player,
      damage = n,
      skillName = beizhu.name,
    }
  elseif choice:startsWith("tj232__chouhai_discard") then
    room:askToDiscard(player, {
      min_num = n,
      max_num = n,
      include_equip = true,
      skill_name = beizhu.name,
      cancelable = false,
    })
  elseif choice:startsWith("tj232__chouhai_draw") then
    player:drawCards(n, beizhu.name)
  end
end

beizhu:addAuxActiveSkill("#tj232__chouhai_active", {
  card_num = 0,
  target_num = 1,
  interaction = function (self, player)
    return UI.ComboBox {
      choices = self.choices,
      all_choices = {
        player:getMark("tj232__chouhai1")..":::1",
        player:getMark("tj232__chouhai2")..":::2",
        player:getMark("tj232__chouhai3")..":::3",
      },
    }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
})

beizhu:addEffect(fk.TurnEnd, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(beizhu.name) and #beizhuChoices(player) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = beizhuChoices(player),
      all_choices = {
        player:getMark("tj232__chouhai1")..":::1",
        player:getMark("tj232__chouhai2")..":::2",
        player:getMark("tj232__chouhai3")..":::3",
      },
      skill_name = beizhu.name,
      prompt = "#tj232__chouhai-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local choices = {}
    if choice:endsWith("1") then
      choices = { player:getMark("tj232__chouhai3")..":::3" }
    elseif choice:endsWith("3") then
      choices = { player:getMark("tj232__chouhai1")..":::1" }
    else
      choices = { player:getMark("tj232__chouhai1")..":::1", player:getMark("tj232__chouhai3")..":::3" }
      local tasks = beizhuChoices(player)
      if #tasks < 3 then
        if #tasks == 2 then
          table.removeOne(tasks, choice)
        end
        if tasks[1]:endsWith("1") then
          choices = { player:getMark("tj232__chouhai3")..":::3" }
        elseif tasks[1]:endsWith("3") then
          choices = { player:getMark("tj232__chouhai1")..":::1" }
        end
      end
    end
    beizhuEffect(player, choice)
    if player.dead then return end
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#tj232__chouhai_active",
      prompt = "#tj232__chouhai-choose",
      cancelable = false,
      extra_data = {
        choices = choices,
      }
    })
    if not (success and dat) then
      dat = {}
      dat.targets = { player }
      dat.interaction = choices[1]
    end
    room:doIndicate(player, dat.targets)
    beizhuEffect(dat.targets[1], dat.interaction)
  end,
})

local mapper = {
  tj232__chouhai_damage = "damaged",
  tj232__chouhai_discard = "discard_card",
  tj232__chouhai_draw = "draw_card",
}

beizhu:addEffect(fk.TurnStart, {
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = {}
    table.insert(choices, "tj232__chouhai_swap:::"..mapper[player:getMark("tj232__chouhai1")]..":"..mapper[player:getMark("tj232__chouhai2")])
    table.insert(choices, "tj232__chouhai_swap:::"..mapper[player:getMark("tj232__chouhai2")]..":"..mapper[player:getMark("tj232__chouhai3")])
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = beizhu.name,
      prompt = "#tj232__chouhai-swap",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = table.indexOf(choices, choice) })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    local str1, str2 = player:getMark("tj232__chouhai1"), player:getMark("tj232__chouhai2")
    if choice == 2 then
      str1, str2 = player:getMark("tj232__chouhai2"), player:getMark("tj232__chouhai3")
      room:setPlayerMark(player, "tj232__chouhai2", str2)
      room:setPlayerMark(player, "tj232__chouhai3", str1)
    else
      room:setPlayerMark(player, "tj232__chouhai1", str2)
      room:setPlayerMark(player, "tj232__chouhai2", str1)
    end
  end,
})

beizhu:addAcquireEffect(function (self, player, is_start, src)
  local room = player.room
  room:setPlayerMark(player, "tj232__chouhai1", "tj232__chouhai_damage")
  room:setPlayerMark(player, "tj232__chouhai2", "tj232__chouhai_discard")
  room:setPlayerMark(player, "tj232__chouhai3", "tj232__chouhai_draw")
end)

-- AI：每个选项估值（受伤 -200/点，弃牌 -40/张，摸牌 +40/张）；自己执行一项、另一名角色执行剩下的一项：
-- 有害的给敌人、有利的给队友，总收益 > 0 才发动。回合开始时不交换选项（默认顺序已经很合适）。
-- 执行“弃牌”时弃最不值钱的。
local function chouhaiValue(choice, who)
  local n = tonumber(choice:split(":")[4]) or 1
  if choice:startsWith("tj232__chouhai_damage") then return -200 * n end
  if choice:startsWith("tj232__chouhai_discard") then return -40 * math.min(n, #who:getCardIds("he")) end
  return 40 * n
end
local function chouhaiOther(ai, choice)
  -- best target + value for making someone else execute `choice`
  local best, best_v = nil, -100000
  for _, p in ipairs(ai.room.alive_players) do
    local v = chouhaiValue(choice, p)
    if ai:isEnemy(p) then v = -v elseif not ai:isFriend(p) then v = 0 end
    if p == ai.player then v = chouhaiValue(choice, p) end
    if v > best_v then best, best_v = p, v end
  end
  return best, best_v
end
local function chouhaiRest(player, choice)
  if choice:endsWith("1") then return { player:getMark("tj232__chouhai3") .. ":::3" } end
  if choice:endsWith("3") then return { player:getMark("tj232__chouhai1") .. ":::1" } end
  return { player:getMark("tj232__chouhai1") .. ":::1", player:getMark("tj232__chouhai3") .. ":::3" }
end
beizhu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if ai.data[6] == "#tj232__chouhai-swap" then
      return { table.contains(choices, "Cancel") and "Cancel" or choices[1] }, 0
    end
    local best, best_v = nil, 0
    for _, c in ipairs(choices) do
      if c ~= "Cancel" then
        local rest_v = -100000
        for _, r in ipairs(chouhaiRest(ai.player, c)) do
          local _, v = chouhaiOther(ai, r)
          rest_v = math.max(rest_v, v)
        end
        local v = chouhaiValue(c, ai.player) + rest_v
        if c:startsWith("tj232__chouhai_damage") and ai.player.hp <= (tonumber(c:split(":")[4]) or 1) then v = -100000 end
        if v > best_v then best, best_v = c, v end
      end
    end
    if best then return { best }, 1 end
    return { table.contains(choices, "Cancel") and "Cancel" or choices[1] }, 0
  end,
})
beizhu:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= "#tj232__chouhai_active" then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux and aux ~= self then return aux:think(ai) end
      return nil
    end
    if ai.command ~= "AskForUseActiveSkill" then return nil end
    local best, best_c, best_v = nil, nil, -100000
    for _, c in ipairs((ai.data[4] or {}).choices or {}) do
      local p, v = chouhaiOther(ai, c)
      if p and v > best_v then best, best_c, best_v = p, c, v end
    end
    if best then return { {}, { best }, best_c }, 1 end
  end,
})
beizhu:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return table.slice(cards, 1, (data.min_num or 1) + 1), 0
  end,
})

return beizhu
