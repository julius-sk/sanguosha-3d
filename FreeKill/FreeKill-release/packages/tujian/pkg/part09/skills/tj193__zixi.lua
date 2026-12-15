-- General: 乐大乔 (tj193__ledaqiao) / Skill: 姊希
-- adapted from tenyear/pkg/tenyear_huicui/skills/zixi.lua
local zixi = fk.CreateSkill {
  name = "tj193__zixi",
}

Fk:loadTranslationTable{
  ["tj193__zixi"] = "姊希",
  [":tj193__zixi"] = "①出牌阶段开始时或结束时，你可以将至多2张“琴”置入一名角色的判定区； ②当你使用基本牌或普通锦囊牌指定一名角色为唯一目标后，你可以根据其判定区内的牌数执行对应效果：一张，此牌对其额外结算一次；两张，你摸两张牌；三张，获得其场上所有牌并对其造成3点伤害。",

  ["#tj193__zixi-choose"] = "姊希：你可以将至多两张“琴”置入一名角色的判定区",
  ["#tj193__zixi-invoke1"] = "姊希：你可以令%arg对 %dest 额外结算一次",
  ["#tj193__zixi-invoke2"] = "姊希：你可以摸两张牌",
  ["#tj193__zixi-invoke3"] = "姊希：你可以获得 %dest 场上所有牌并对其造成3点伤害！",
  ["#tj193__zixi-name"] = "姊希：选择%arg置入 %dest 判定区的牌名",

}

local delayedTrickNames = { "indulgence", "supply_shortage", "lightning" }

zixi:addAuxActiveSkill("#tj193__zixi_active", {
  prompt = function(self, player, selected_cards, selected_targets)
    if #selected_cards > 0 and #selected_targets > 0 then
      local i = 1 + #(self.interaction.data or {})
      if i <= #selected_cards then
        return "#tj193__zixi-name::" .. selected_targets[1].id .. ":" .. Fk:getCardById(selected_cards[i]):toLogString()
      end
    end
    return "#tj193__zixi-choose"
  end,
  min_card_num = 1,
  max_card_num = 2,
  target_num = 1,
  card_filter = function(self, player, to_select, selected, selected_targets)
    local max_num = 2
    if #selected_targets > 0 then
      local to = selected_targets[1]
      max_num = math.min(2, #table.filter(delayedTrickNames, function(name)
        return not to:hasDelayedTrick(name)
      end))
    end
    return #selected < max_num and Fk:getCardById(to_select, true):getMark("tj193__qiqin") > 0
  end,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and not table.contains(to_select.sealedSlots, Player.JudgeSlot) and
    not table.every(delayedTrickNames, function(name)
      return to_select:hasDelayedTrick(name)
    end)
  end,
  update_interaction = function(self, player, selected_cards, selected_targets, extra_data)
    local spec = self.interaction.spec or {}
    local dat = self.interaction.data
    spec.UIrequest = table.simpleClone(dat)
    if dat.option then
      if dat.option == "Cancel" then
        --FIXME(邪道实现): 直接修改req来取消self.pendings选牌
        local handler = ClientInstance.current_request_handler
        if handler then
          handler.pendings = {}
        end
        spec.result = nil
      else
        if spec.result then
          table.insert(spec.result.options, dat.option )
        else
          spec.result = { options = { dat.option } }
        end
        spec.UIrequest.selected_targets = selected_targets
        dat.autoTarget = false
      end
    end
    self.interaction.data = (spec.result or {}).options
  end,
  refresh_interaction = function(self, player, selected_cards, selected_targets, extra_data)
    local spec = self.interaction.spec or {}
    local refresh_data = {}
    local tos = selected_targets
    local req = spec.UIrequest or {}
    if #tos == 0 and req.selected_targets and #req.selected_targets > 0 then
      --interaction.data变化会掉目标，要在这里补上
      local handler = ClientInstance.current_request_handler
      if handler then
        tos = req.selected_targets
        handler:selectTarget(tos[1].id, { selected = true })
      end
    end
    if spec.UIrequest == nil then
      --重选卡牌和目标均需要清除choices
      spec.result = nil
      self.interaction.data = nil
    end
    if #selected_cards > 0 and #tos > 0 then
      local to = tos[1]
      local op_spec = {   ---@class OptionBoxParams
        options = {},
        all_options = delayedTrickNames,
      }
      local selected = (spec.result or {}).options or {}
      if #selected_cards == #selected then
        local h = ClientInstance.current_request_handler
        if h then
          h:update("Button", "OK", "")
          h:_finish()
        end
        spec.UIrequest = nil
        return
      end
      op_spec.options = table.filter(delayedTrickNames, function(name)
        return not (table.contains(selected, name) or table.contains(to.sealedSlots, Player.JudgeSlot) or to:hasDelayedTrick(name))
      end)
      refresh_data.optionBox = UI.OptionBox(op_spec)
    end
    spec.UIrequest = nil
    return refresh_data
  end,
})

local spec = { ---@type TrigSkelSpec<fun(self: TriggerSkill, event: PhaseEvent, target: ServerPlayer, player: ServerPlayer, data: PhaseData):any>
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zixi.name) and player.phase == Player.Play and
      not player:isNude() and
      table.find(player.room.alive_players, function(p)
        return not (table.contains(p.sealedSlots, Player.JudgeSlot) or table.every(delayedTrickNames, function(name)
          return p:hasDelayedTrick(name)
        end))
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local _, dat = room:askToUseActiveSkill(player, {
      skill_name = "#tj193__zixi_active",
      --prompt = "#tj193__zixi-choose",
      cancelable = true,
      extra_data = {
        skillName = zixi.name,
      }
    })
    -- 每张牌都要有对应的延时锦囊牌名，否则视为取消（电脑或超时可能不给牌名）
    if dat and type(dat.interaction) == "table" and #dat.interaction >= #(dat.cards or {}) and #(dat.cards or {}) > 0 then
      event:setCostData(self, { tos = dat.targets, cards = dat.cards, extra_data = dat.interaction })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local dat = event:getCostData(self)
    local to = dat.tos[1] ---@type ServerPlayer
    local cards = dat.cards ---@type integer[]
    local names = dat.extra_data ---@type string[]
    ---@type CardsMoveInfo[]
    local moves = {}
    for i = 1, #cards, 1 do
      local card = Fk:cloneCard(names[i], nil, nil, zixi.name, cards[i])
      -- 船新奇技淫巧，详见判定阶段代码
      ---@diagnostic disable-next-line
      card.skill = Fk.skills["default_card_skill"]
      ---@class CardsMoveInfo
      local move = {
        from = player,
        to = to,
        toArea = Player.Judge,
        ids = card.subcards,
        moveReason = fk.ReasonJustMove,
        skillName = zixi.name,
        proposer = player,
        virtualEquip = card,
        moveVisible = true,
      }
      table.insert(moves, move)
    end
    room:moveCards(table.unpack(moves))
  end,
}

zixi:addEffect(fk.EventPhaseStart, spec)
zixi:addEffect(fk.EventPhaseEnd, spec)

zixi:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zixi.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and
      not table.contains(data.card.skillNames, zixi.name) and
      data:isOnlyTarget(data.to) and #data.to:getCardIds("j") > 0 and #data.to:getCardIds("j") < 4
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = zixi.name,
      prompt = "#tj193__zixi-invoke"..#data.to:getCardIds("j").."::"..data.to.id..":"..data.card:toLogString(),
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local x = #data.to:getCardIds("j")
    if x == 1 then
      data.extra_data = data.extra_data or {}
      data.extra_data.zixi = {
        from = player,
        to = data.to,
        subTos = data.use.subTos,
      }
    elseif x == 2 then
      room:drawCards(player, 2, zixi.name)
    elseif x == 3 then
      room:obtainCard(player, data.to:getCardIds("ej"), true, fk.ReasonPrey, player, zixi.name)
      if not data.to.dead then
        room:damage{
          from = player,
          to = data.to,
          damage = 3,
          skillName = zixi.name,
        }
      end
    end
  end,
})

zixi:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if data.extra_data and data.extra_data.zixi and not player.dead then
      local use = table.simpleClone(data.extra_data.zixi)
      if use.from == player then
        local card = Fk:cloneCard(data.card.name, data.card.suit, 0, zixi.name)
        card.color = data.card.color
        if player:prohibitUse(card) then return end
        use.card = card
        if not use.to.dead and not player:isProhibited(use.to, card) then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local use = table.simpleClone(data.extra_data.zixi)
    local card = Fk:cloneCard(data.card.name, data.card.suit, 0, zixi.name)
    card.color = data.card.color
    room:useCard{
      from = player,
      tos = {use.to},
      card = card,
      extraUse = true,
      subTos = use.subTos,
    }
  end,
})

-- AI ①: 把至多两张“琴”放进判定区牌最多（凑到3张）的敌人判定区
zixi:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.command ~= "AskForUseActiveSkill" or ai.data[1] ~= "#tj193__zixi_active" then return nil end
    local player = ai.player
    local qin = table.filter(player:getCardIds("h"), function(id)
      return Fk:getCardById(id):getMark("tj193__qiqin") > 0
    end)
    if #qin == 0 then return nil end
    ai:sortCards(qin, "keep_value")
    local best, best_n
    for _, p in ipairs(ai.room.alive_players) do
      if ai:isEnemy(p) and not table.contains(p.sealedSlots, Player.JudgeSlot) then
        local free = table.filter(delayedTrickNames, function(n) return not p:hasDelayedTrick(n) end)
        local j = #p:getCardIds("j")
        local k = math.min(2, #free, #qin, 3 - j)
        if k > 0 and (not best or j + k > best_n) then best, best_n = { p, free, k }, j + k end
      end
    end
    if not best then return nil end
    return { table.slice(qin, 1, best[3] + 1), { best[1] }, table.slice(best[2], 1, best[3] + 1) }, 50
  end,
})
-- AI ②: 摸两张总发动；额外结算/拿牌加3点伤害只对敌人
zixi:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    if parts[1] == "#tj193__zixi-invoke2" then return true end
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return zixi
