-- General: tj280__moujiaxu (谋贾诩)  Skill: tj280__fumou (覆谋)
-- adapted from tenyear/pkg/tenyear_mou/skills/fumou.lua (GPL-3.0)

-- inlined from utility/utility.lua (Utility.SetSwitchSkillState, GPL-3.0) so this file has no package dependency
local function setSwitchSkillState(player, skill_name, switch_state)
  if switch_state == nil then
    switch_state = player:getSwitchSkillState(skill_name, true)
  end
  if player:getSwitchSkillState(skill_name, true) == switch_state then
    player.room:setPlayerMark(player, MarkEnum.SwithSkillPreName .. skill_name, switch_state)
    player:setSkillUseHistory(skill_name, 0, Player.HistoryGame)
  end
end
local fumou = fk.CreateSkill {
  name = "tj280__fumou",
  tags = { Skill.Switch },
}

Fk:loadTranslationTable{
  ["#tymou_switch-choice"] = "%arg：选择阴阳状态",
  ["tymou_switch"] = "%arg（%arg2）",
  ["tj280__fumou"] = "覆谋",
  [":tj280__fumou"] = "转换技，游戏开始时可自选状态。出牌阶段限一次，你可以观看一名其他角色的手牌并展示其中至多半数张（向上取整），①你令另一名其他角色获得展示的牌，然后你与失去牌的角色各摸等量张牌；②其依次使用展示牌（无距离限制且不可被响应）。",

  ["#tj280__fumou-yang"] = "覆谋：观看一名其他角色的手牌，并将其中一半的牌交给另一名其他角色",
  ["#tj280__fumou-yin"] = "覆谋：观看一名其他角色的手牌，令其依次使用其中一半的牌",
  ["#tj280__fumou-show"] = "覆谋：展示 %dest 的至多%arg张手牌",
  ["#tj280__fumou-choose"] = "覆谋：选择一名其他角色，令其获得 %dest 展示的这些牌",
  ["#tj280__fumou-use"] = "覆谋：请使用 %arg（无距离限制且不能被响应）",

}


fumou:addEffect("active", {
  anim_type = "switch",
  card_num = 0,
  target_num = 1,
  prompt = function (self, player)
    return "#tj280__fumou-"..player:getSwitchSkillState(fumou.name, false, true)
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(fumou.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected, selected_cards)
    return to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    setSwitchSkillState(player, fumou.name, player:getSwitchSkillState(fumou.name, false))
    local cards = target:getCardIds("h")
    local x = (#cards + 1) // 2
    cards = room:askToChooseCards(player, {
      min = 1,
      max = x,
      target = target,
      skill_name = fumou.name,
      prompt = "#tj280__fumou-show::" .. target.id .. ":" .. x,
      flag = { card_data = { { target.general, cards } } }
    })
    target:showCards(cards)
    room:delay(1000)

    if player:getSwitchSkillState(fumou.name, true) == fk.SwitchYang then
      local targets = room:getOtherPlayers(target, false)
      table.removeOne(targets, player)
      if #targets == 0 then return end
      local to = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = 1,
        prompt = "#tj280__fumou-choose::" .. target.id,
        skill_name = fumou.name,
        cancelable = false,
      })[1]
      room:obtainCard(to, cards, true, fk.ReasonPrey, to, fumou.name)
      x = #cards
      if not player.dead then
        player:drawCards(x, fumou.name)
      end
      if not target.dead then
        target:drawCards(x, fumou.name)
      end
    else
      local card
      for _, id in ipairs(cards) do
        if target.dead then break end
        if table.contains(target:getCardIds("h"), id) then
          card = Fk:getCardById(id)
          if target:canUse(card, {bypass_distances = true, bypass_times = true}) then
            local use = room:askToUseRealCard(target, {
              pattern = {id},
              skill_name = fumou.name,
              prompt = "#tj280__fumou-use:::" .. card:toLogString(),
              extra_data = {
                bypass_times = true,
                bypass_distances = true,
              },
              cancelable = false,
              skip = true,
            })
            if use then
              use.disresponsiveList = table.simpleClone(room.players)
              room:useCard(use)
            end
          end
        end
      end
    end
  end,
})

fumou:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(fumou.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tymou_switch:::tj280__fumou:yang", "tymou_switch:::tj280__fumou:yin" },
      skill_name = fumou.name,
      prompt = "#tymou_switch-choice:::tj280__fumou",
    })
    choice = choice:endsWith("yang") and fk.SwitchYang or fk.SwitchYin
    setSwitchSkillState(player, fumou.name, choice)
  end,
})

-- AI：开局选阳。阳：选手牌最多的敌人（没有就选别人），展示满额、挑其最值钱的牌，交给手牌最少的队友
--   （没有队友就给手牌最少的非敌人/敌人）；阴：只对有手牌的队友用，展示其伤害牌和锦囊（令其无距离、不可响应地使用）。
fumou:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    for _, c in ipairs(ai.data[1]) do
      if c:endsWith("yang") then return { c }, 1 end
    end
    return { ai.data[1][1] }, 0
  end,
})

fumou:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command == "AskForUseActiveSkill" and ai.data[1] ~= self.skill_name then
      local aux = ai:findStrategyOfSkill(Fk.Ltk.AI.ActiveStrategy, ai.data[1])
      if aux then return aux:think(ai) end
      return nil
    end
    local player = ai.player
    local yang = player:getSwitchSkillState(self.skill_name, false, true) == "yang"
    local best, best_n = nil, 0
    for _, p in ipairs(ai:getEnabledTargets()) do
      local n = p:getHandcardNum()
      if yang then
        if ai:isEnemy(p) then n = n + 10 end
      elseif not ai:isFriend(p) or not table.find(p:getCardIds("h"), function(id)
        local c = Fk:getCardById(id)
        return c.is_damage_card or c.type == Card.TypeTrick
      end) then
        n = 0
      end
      if n > best_n then best, best_n = p, n end
    end
    if best then return { {}, { best } }, 80 end
  end,
})

fumou:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data
    local to = ai.room:getPlayerById(ex.to)
    local ids = {}
    for _, area in ipairs(ai.data.data) do table.insertTable(ids, area[2]) end
    local yang = ai.player:getSwitchSkillState(self.skill_name, true, true) == "yang"
    if not yang then
      ids = table.filter(ids, function(id)
        local c = Fk:getCardById(id)
        return c.is_damage_card or c.type == Card.TypeTrick
      end)
    end
    if #ids == 0 then return nil end
    ai:sortCards(ids, "keep_value", ai:isEnemy(to))
    return table.slice(ids, 1, ex.max + 1), 1
  end,
})

fumou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local targets = ai:getEnabledTargets()
    local function score(p)
      return (ai:isFriend(p) and 100 or (ai:isEnemy(p) and -100 or 0)) - p:getHandcardNum()
    end
    table.sort(targets, function(a, b) return score(a) > score(b) end)
    return { targets[1] }, 1
  end,
})

return fumou
