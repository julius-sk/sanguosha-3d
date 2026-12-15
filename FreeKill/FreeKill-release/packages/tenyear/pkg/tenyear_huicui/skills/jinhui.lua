local jinhui = fk.CreateSkill {
  name = "jinhui",
}

Fk:loadTranslationTable{
  ["jinhui"] = "锦绘",
  [":jinhui"] = "出牌阶段限一次，你可以亮出牌堆里随机三张牌名各不相同且目标数为一的非伤害牌，然后选择一名其他角色，该角色使用其中一张，"..
  "然后你可以依次使用其余两张（必须选择你或其为目标，无距离限制）。",

  ["#jinhui"] = "锦绘：亮出牌堆顶三张牌，令一名角色使用其中一张，你使用其余两张",
  ["#jinhui-choose"] = "锦绘：令一名其他角色使用其中一张牌，然后你可以使用其余两张",
  ["#jinhui-use"] = "锦绘：使用其中一张牌（必须指定你或 %src 为目标），然后其可以使用其余两张",
  ["#jinhui2-use"] = "锦绘：你可以使用其中的牌（必须指定你或 %dest 为目标）",

  ["$jinhui1"] = "大则盈尺，小则方寸。",
  ["$jinhui2"] = "十指纤纤，万分机巧。",
}

jinhui:addEffect("active", {
  anim_type = "support",
  prompt = "#jinhui",
  card_num = 0,
  target_num = 0,
  max_phase_use_time = 1,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local skillName = jinhui.name
    local player = effect.from
    local cardMap = {}
    local cardName
    for _, id in ipairs(room.draw_pile) do
      local card = Fk:getCardById(id)
      --伤害牌、【闪电】、【闪】、【无懈可击】、【借刀杀人】除外
      if card.damage_type == nil and not card.is_passive then
        local skill = card.skill
        --带player判断似乎不太合适，但是没有其他办法
        local x = skill:getMinTargetNum(player)
        if (x == 0 and not card.multiple_targets) or x == 1 then
          cardName = card.trueName
          cardMap[cardName] = cardMap[cardName] or {}
          table.insert(cardMap[cardName], id)
        end
      end
    end

    local cards = {}
    while #cards < 3 and next(cardMap) ~= nil do
      local dicLength = 0
      for _, ids in pairs(cardMap) do
        dicLength = dicLength + #ids
      end

      local index = math.random(1, dicLength)
      dicLength = 0
      for name, ids in pairs(cardMap) do
        dicLength = dicLength + #ids
        if dicLength >= index then
          table.insert(cards, ids[dicLength - index + 1])
          cardMap[name] = nil
          break
        end
      end
    end

    --必须亮足三张
    if #cards < 3 then return end

    room:turnOverCardsFromDrawPile(player, cards, skillName)
    if player.dead or #room.alive_players < 2 then
      room:cleanProcessingArea(cards)
      return
    end
    local target = room:askToChoosePlayers(player, {
      targets = room:getOtherPlayers(player, false),
      min_num = 1,
      max_num = 1,
      prompt = "#jinhui-choose",
      skill_name = skillName,
      cancelable = false,
    })[1]

    ---@param playerA ServerPlayer
    ---@param playerB ServerPlayer
    ---@param cancelable boolean
    ---@return boolean
    local doJinHui = function(playerA, playerB, cancelable)
      if playerA.dead or playerB.dead then return false end
      local ids = table.filter(cards, function(id)
        if room:getCardArea(id) == Card.Processing then
          local card = Fk:getCardById(id)
          local skill = card:getSkill(playerA)
          local x = skill:getMinTargetNum(playerA)
          --系统选目标的牌只能以自己为目标；手动选目标的牌必须以对方为目标
          if x == 0 then
            return playerA:canUseTo(card, playerA, { bypass_distances = true, bypass_times = true })
          elseif x == 1 then
            return playerA:canUseTo(card, playerB, { bypass_distances = true, bypass_times = true })
          end
        end
    end)
      if #ids == 0 then return false end
      --FIXME: 点击窗口的卡牌之后直接返回比较好，但目前没这个功能
      ids = room:askToChooseCards(playerA, {
        target = playerA,
        min = cancelable and 0 or 1,
        max = 1,
        flag = {
          card_data = {
            { skillName, ids }
          }
        },
        skill_name = skillName,
        prompt = cancelable and "#jinhui2-use::" .. playerB.id or "#jinhui-use:" .. playerB.id,
      })
      if #ids == 0 then return false end
      local card = Fk:getCardById(ids[1])
      local to = playerA
      if card:getSkill(playerA):getMinTargetNum(playerA) > 0 then
        to = playerB
      end
      room:useCard({
        from = playerA,
        tos = { to },
        card = card,
        extraUse = true
      })
      return true
    end

    doJinHui(target, player, false)

    while doJinHui(player, target, true) do
    end

    room:cleanProcessingArea(cards, skillName)
  end
})

return jinhui
