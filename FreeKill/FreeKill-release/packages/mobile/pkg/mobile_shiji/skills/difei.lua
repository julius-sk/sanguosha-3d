
local difei = fk.CreateSkill {
  name = "difei",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["difei"] = "抵诽",
  [":difei"] = "锁定技，每回合你首次受到伤害后，你令一名角色摸一张牌或弃置一张牌，然后你展示所有手牌，"..
  "除非有展示牌与对你造成伤害的牌花色相同，否则你回复1点体力。",

  ["#difei-choose"] = "抵诽：令一名角色摸一张牌或弃置一张牌",

  ["$difei1"] = "称病不见，待其自露马脚。",
  ["$difei2"] = "孙氏之诽，伤不到我分毫。",
}

difei:addAuxActiveSkill("#difei_active", {
  card_num = 0,
  target_num = 1,
  interaction = UI.OptionBox { options = { "draw1", "discard1" }, direct_send = true },
  card_filter = Util.FalseFunc,
  target_filter = function (self, player, to_select, selected)
    return #selected == 0
  end,
  refresh_interaction = function (self, player, selected_cards, selected_targets, extra_data)
    if #selected_targets == 1 then
      if selected_targets[1]:isNude() then
        return { "draw1" }
      else
        return { "draw1", "discard1" }
      end
    end
    return {}
  end,
})

difei:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(difei.name) then
      local damage_events = player.room.logic:getActualDamageEvents(1, function(e)
        return e.data.to == player
      end, Player.HistoryTurn)
      return #damage_events == 1 and damage_events[1].data == data
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = "#difei_active",
      prompt = "#difei-choose",
      cancelable = false,
    })
    if not (success and dat) then
      dat = {}
      dat.interaction = "draw1"
      dat.targets = { player }
    end
    local to = dat.targets[1]
    if dat.interaction == "draw1" then
      to:drawCards(1, difei.name)
    else
      room:askToDiscard(to, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = difei.name,
        cancelable = false,
      })
    end
    if player.dead then return end
    local cards = player:getCardIds("h")
    local yes = data.card and
      not table.find(cards, function (id)
        return data.card:compareSuitWith(Fk:getCardById(id))
      end)
    player:showCards(cards)
    if not player.dead and yes then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = difei.name
      }
    end
  end,
})

return difei
