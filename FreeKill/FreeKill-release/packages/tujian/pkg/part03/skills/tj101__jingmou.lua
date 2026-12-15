-- General: tj101__mouzhugeliang (谋诸葛亮)  Skill: 靖谋
-- adapted from tenyear/pkg/tenyear_mou/skills/jingmou.lua (FreeKill community package, GPL-3.0)

local tj101__jingmou = fk.CreateSkill {
  name = "tj101__jingmou",
  tags = { Skill.Switch },
  related_skills = { "tj101__dingnan" },
}

Fk:loadTranslationTable{
  ["tj101__jingmou"] = "靖谋",
  [":tj101__jingmou"] = "转换技，游戏开始时可自选状态。任意角色出牌阶段开始时，若你未有记录的花色或牌的类型，你可弃置任意张牌并秘密记录其中包含的至多三种花色与牌类型。有角色使用与你记录的花色或类型相同的牌时，移除该记录。①你可令此牌无效并弃置牌堆顶一张牌，若与此牌花色一致对其造成1点火焰伤害；②此牌结算后将其交给任意一名角色。若你移除过所有花色与类型，你获得“定南”。",

  ["@[tj101__jingmou]"] = "靖谋",
  ["#tj101__jingmou-discard"] = "靖谋：弃置任意张牌，记录其中包含的花色与类别各一种",
  ["#tj101__jingmou-suit"] = "靖谋：请选择要记录的花色",
  ["#tj101__jingmou-type"] = "靖谋：请选择要记录的类别",
  ["#tj101__jingmou-negate"] = "靖谋：是否令此%arg无效，并可能对 %dest 造成1点火焰伤害？",
  ["#tj101__jingmou-choose"] = "靖谋：将%arg交给一名角色",

  ["#JingMouRemoved"] = "已移除过的花色和类别",
  ["#JingMouSuits"] = "当前记录的花色",
  ["#JingMouTypes"] = "当前记录的类别",
  ["#JingMouNone"] = "无",

}

local U = require "packages.utility.utility"

tj101__jingmou:addEffect(fk.EventPhaseStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if not (target.phase == Player.Play and player:hasSkill(tj101__jingmou.name)) then
      return false
    end

    local record = player:getMark("@[tj101__jingmou]")
    record = type(record) == "table" and record or {}
    return #(record.suits or {}) == 0 and #(record.types or {}) == 0
  end,
  on_cost = function(self, event, target, player, data)
    local ids = player.room:askToDiscard(player, {
      min_num = 1,
      max_num = #player:getCardIds("he"),
      skill_name = tj101__jingmou.name,
      include_equip = true,
      prompt = "#tj101__jingmou-discard",
      skip = true,
    })

    if #ids > 0 then
      event:setCostData(self, { cards = ids, no_switch = true })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj101__jingmou.name
    local room = player.room

    ---@type integer[]
    local cards = event:getCostData(self).cards

    local props = {}
    table.forEach(cards, function(id)
      local card = Fk:getCardById(id)
      table.insertIfNeed(props, card:getTypeString())
      if card.suit ~= Card.NoSuit then
        table.insertIfNeed(props, card:getSuitString())
      end
    end)

    room:throwCard(cards, skillName, player, player)
    if not player:isAlive() then
      return false
    end

    local record = player:getMark("@[tj101__jingmou]")
    record = type(record) == "table" and record or {}

    props = room:askToChoices(player, {
      choices = props,
      min_num = 1,
      max_num = 3,
      skill_name = skillName,
      prompt = "#tj101__jingmou-suit:::",
      cancelable = false,
      all_choices =
      {
        "basic", "trick", "equip",
        "spade", "heart", "club", "diamond"
      },
    })

    record.suits = record.suits or {}
    record.types = record.types or {}

    local types = { "basic", "trick", "equip" }

    for _, prop in ipairs(props) do
      if table.contains(types, prop) then
        table.insertIfNeed(record.types, prop)
      else
        table.insertIfNeed(record.suits, prop)
      end
    end

    room:setPlayerMark(player, "@[tj101__jingmou]", record)
  end,
})

tj101__jingmou:addEffect(fk.CardUsing, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    local record = player:getMark("@[tj101__jingmou]")
    if not (player:hasSkill(tj101__jingmou.name) and record ~= 0) then
      return false
    end

    record = type(record) == "table" and record or {}
    if
      table.contains(record.suits or {}, data.card:getSuitString()) or
      table.contains(record.types or {}, data.card:getTypeString())
    then
      if player:getSwitchSkillState(tj101__jingmou.name) == fk.SwitchYang then
        return true
      else
        local logic = player.room.logic
        local e = logic:getCurrentEvent()
        while e do
          if e.event == GameEvent.UseCard then
            if table.contains((e.data.extra_data or {}).jingmouYinOwner or {}, player) then
              return false
            end
          end
          e = e.parent
        end
        return true
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local switchState = player:getSwitchSkillState(tj101__jingmou.name)
    ---@type CostData
    local costData = { switchState = switchState }
    if switchState == fk.SwitchYin then
      costData.no_switch = true
      costData.mute = true
    end
    event:setCostData(self, costData)
    return true
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj101__jingmou.name
    local room = player.room
    local switchState = event:getCostData(self).switchState

    if switchState == fk.SwitchYang then
      U.SetSwitchSkillState(player, skillName, fk.SwitchYin)
    end

    local record = player:getMark("@[tj101__jingmou]")
    record = type(record) == "table" and record or {}
    local curSuit = data.card:getSuitString()
    if table.contains(record.suits or {}, curSuit) then
      table.removeOne(record.suits, curSuit)
      record.removed = record.removed or {}
      table.insertIfNeed(record.removed, curSuit)
    end

    local curType = data.card:getTypeString()
    if table.contains(record.types or {}, curType) then
      table.removeOne(record.types, curType)
      record.removed = record.removed or {}
      table.insertIfNeed(record.removed, curType)
    end

    room:setPlayerMark(player, "@[tj101__jingmou]", record)
    if #(record.removed or {}) > 6 then
      room:handleAddLoseSkills(player, "tj101__dingnan")
    end

    if switchState == fk.SwitchYang then
      if room:askToSkillInvoke(player, {
        skill_name = skillName,
        prompt = "#tj101__jingmou-negate::" .. data.from.id .. ":" .. data.card:toLogString(),
      }) then
        data:setNullified()
        local ids = room:getNCards(1)
        local suit = Fk:getCardById(ids[1]).suit
        room:moveCardTo(ids, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, skillName, nil, true, player)
        if suit == data.card.suit then
          room:damage{
            from = player,
            to = data.from,
            damage = 1,
            damageType = fk.FireDamage,
            skillName = skillName,
          }
        end
      end
    else
      data.extra_data = data.extra_data or {}
      data.extra_data.jingmouYinOwner = data.extra_data.jingmouYinOwner or {}
      table.insert(data.extra_data.jingmouYinOwner, player)
    end
  end,
})

tj101__jingmou:addEffect(fk.CardUseFinished, {
  anim_type = "switch",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj101__jingmou.name) and
      player:getSwitchSkillState(tj101__jingmou.name) == fk.SwitchYin and
      table.contains((data.extra_data or {}).jingmouYinOwner or {}, player)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj101__jingmou.name
    U.SetSwitchSkillState(player, skillName, fk.SwitchYang)
    local room = player.room
    if room:getCardArea(data.card) ~= Card.Processing then return end
    local to = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = room.alive_players,
      skill_name = skillName,
      prompt = "#tj101__jingmou-choose:::" .. data.card:toLogString(),
      cancelable = false,
    })[1]
    room:obtainCard(to, data.card, true, fk.ReasonGive, player, skillName)
  end,
})

tj101__jingmou:addEffect(fk.GameStart, {
  mute = true,
  is_delay_effect = true,
  priority = 1.5,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj101__jingmou.name, true)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "tymou_switch:::tj101__jingmou:yang", "tymou_switch:::tj101__jingmou:yin" },
      skill_name = tj101__jingmou.name,
      prompt = "#tymou_switch-choice:::tj101__jingmou",
    })
    choice = choice:endsWith("yang") and fk.SwitchYang or fk.SwitchYin
    U.SetSwitchSkillState(player, tj101__jingmou.name, choice)
  end,
})

Fk:addQmlMark{
  name = tj101__jingmou.name,
  how_to_show = function(name, value, player)
    return " "
  end,
  qml = function(name, value, player)
    if Self == player then
      return {
        url = "packages/tenyear/qml/JingMouBox.qml",
        prop = {
          name = name, value = value,
        },
      }
    end
  end,
}

-- 记录：弃 1~2 张最不值钱、花色类别各不相同的牌（手牌 >= 3 才弃）
tj101__jingmou:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    local data = ai.data[4]
    if data.skillName ~= self.skill_name then return nil end
    local cards = ai:getEnabledCards()
    if #ai.player:getCardIds("h") < 3 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    local pick, seen = {}, {}
    for _, id in ipairs(cards) do
      local c = Fk:getCardById(id)
      if not table.contains(ai.player:getCardIds("e"), id) and not seen[c:getSuitString()] and not seen[c:getTypeString()] then
        table.insert(pick, id)
        seen[c:getSuitString()], seen[c:getTypeString()] = true, true
        if #pick >= 2 then break end
      end
    end
    return pick, 1
  end,
})
-- 记录的花色/类别：类别优先（覆盖面大），记满三项
tj101__jingmou:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, ret = ai.data[1], {}
    for _, c in ipairs({ "basic", "trick", "equip", "spade", "heart", "club", "diamond" }) do
      if table.contains(choices, c) and #ret < 3 then table.insert(ret, c) end
    end
    if #ret == 0 then ret = { choices[1] } end
    return ret, 1
  end,
})
-- ①只让敌人的牌无效
tj101__jingmou:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3] or ""))
    return to ~= nil and ai:isEnemy(to)
  end,
})
-- ②结算后的牌交给手牌最少的友方
tj101__jingmou:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    return { best or ai.player }, 1
  end,
})

return tj101__jingmou
