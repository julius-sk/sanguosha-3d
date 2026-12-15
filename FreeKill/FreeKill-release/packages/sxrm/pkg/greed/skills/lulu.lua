
local lulu = fk.CreateSkill {
  name = "lulu",
}

Fk:loadTranslationTable{
  ["lulu"] = "辘辘",
  [":lulu"] = "若你没有手牌，你可以将其他角色的一张牌当【决斗】使用；指定目标后所有角色同时选择是否展示并交给你一张手牌。",

  ["#lulu"] = "辘辘：将其他角色的一张牌当【决斗】使用",
  ["#lulu-choose"] = "辘辘：选择【决斗】的目标角色",
  ["#lulu-give"] = "辘辘：是否展示并交给 %src 一张手牌？",
}

lulu:addEffect("viewas", {
  anim_type = "offensive",
  pattern = "duel",
  prompt = "#lulu",
  filter_pattern = {
    min_num = 1,
    max_num = 1,
    pattern = ".",
  },
  card_filter = Util.FalseFunc,
  view_as = function(self, player, cards)
    return nil
  end,
  target_filter = function(self, player, to_select, selected, selected_cards, c, extra_data)
    return #selected == 0 and to_select ~= player and not to_select:isNude()
  end,
  feasible = function(self, player, selected, selected_cards, card)
    return #selected == 1
  end,
  on_use = function (self, room, effect, card, params)
    local player = effect.from
    local to = effect.tos[1]
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "he",
      skill_name = lulu.name,
    })
    card = Fk:cloneCard("duel")
    card.skillName = lulu.name
    card:addSubcard(id)
    ---@type UseCardDataSpec
    local use = {
      from = player,
      tos = {},
      card = card,
      extraUse = true
    }
    local new_use = room:askToUseVirtualCard(player, {
      name = "duel",
      subcards = { id },
      prompt = "#lulu-choose",
      skill_name = lulu.name,
      extra_data = params and params.extra_data,
      cancelable = false,
      skip = true,
    })
    if new_use then
      use.tos = new_use.tos
    else
      return
    end
    return use
  end,
  enabled_at_play = function (self, player)
    return player:isKongcheng()
  end,
  enabled_at_response = function (self, player, response)
    return not response and player:isKongcheng()
  end,
})

lulu:addEffect(fk.TargetSpecifying, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and data.firstTarget and
      table.contains(data.card.skillNames, lulu.name) and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isKongcheng()
      end)
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isKongcheng()
    end)
    local result = room:askToJointCards(player, {
      players = targets,
      min_num = 1,
      max_num = 1,
      include_equip = false,
      skill_name = lulu.name,
      cancelable = true,
      prompt = "#lulu-give:"..player.id,
    })
    local moves = {}
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if #(result[p] or {}) > 0 then
        table.insert(moves, {
          ids = result[p],
          from = p,
          fromArea = Card.PlayerHand,
          to = player,
          toArea = Card.PlayerHand,
          moveReason = fk.ReasonGive,
          skillName = lulu.name,
          moveVisible = true,
        })
      end
    end
    if next(moves) then
      room:moveCards(table.unpack(moves))
    end
  end,
})

return lulu
