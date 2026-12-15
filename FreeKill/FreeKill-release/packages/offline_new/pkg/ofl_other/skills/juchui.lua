local juchui = fk.CreateSkill {
  name = "ofl__juchui",
  tags = { Skill.Combo },
}

Fk:loadTranslationTable{
  ["ofl__juchui"] = "据陲",
  [":ofl__juchui"] = "连招技（装备牌+锦囊牌），你可以选择其中一名目标角色，若其体力上限：不大于你，你令其失去或回复1点体力；"..
  "大于你，你声明一种牌的类别并摸三张牌，其本回合不能使用此类别的牌。",

  ["#ofl__juchui-max"] = "据陲：选择一种类别，你摸三张牌，令 %dest 本回合不能使用此类别的牌",
  ["@ofl__juchui_limit-turn"] = "据陲",

  ["$ofl__juchui1"] = "且用胡骨煮绿蚁，敬这天下一碗太平酒！",
  ["$ofl__juchui2"] = "饮尽大漠黄沙，方知此生长刀何向！"
}

juchui:addEffect(fk.CardUsing, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juchui.name) and
      data.extra_data and data.extra_data.combo_skill and data.extra_data.combo_skill[juchui.name] and  --先随便弄个记录，之后再改
      table.find(data.tos, function (p)
        return not p.dead
      end)
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local targets = table.filter(data.tos, function (p)
      return not p.dead
    end)
    targets = room:askToChoosePlayers(player, {
      min_num = 1,
      max_num = 1,
      targets = targets,
      skill_name = juchui.name,
      prompt = "#juchui-choose",
      cancelable = true,
      no_indicate = true,
    })
    if #targets > 0 then
      local to = targets[1]
      local choice
      if to.maxHp > player.maxHp then
        choice = room:askToChoice(player, {
          choices = { "basic", "trick", "equip" },
          skill_name = juchui.name,
          prompt = "#ofl__juchui-max::" .. to.id,
        })
      else
        choice = room:askToChoice(player, {
          choices = { "recover", "loseHp" },
          skill_name = juchui.name,
          prompt = "#juchui-min::"..to.id,
        })
      end
      event:setCostData(self, { tos = { to }, choice = choice })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    if choice == "recover" then
      room:recover {
        who = to,
        num = 1,
        recoverBy = player,
        skillName = juchui.name,
      }
    elseif choice == "loseHp" then
      room:loseHp(to, 1, juchui.name)
    else
      player:drawCards(3, juchui.name)
      if not to.dead then
        room:addTableMarkIfNeed(to, "@ofl__juchui_limit-turn", choice.."_char")
      end
    end
  end,
})

juchui:addEffect(fk.AfterCardUseDeclared, {
  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(juchui.name, true) and data.card.type == Card.TypeTrick
  end,
  on_refresh = function (self, event, target, player, data)
    local room = player.room
    local use_events = room.logic:getEventsByRule(GameEvent.UseCard, 2, function (e)
      return e.data.from == player
    end, Player.HistoryGame)
    if #use_events == 2 and use_events[2].data.card.type == Card.TypeEquip then
      data.extra_data = data.extra_data or {}
      data.extra_data.combo_skill = data.extra_data.combo_skill or {}
      data.extra_data.combo_skill[juchui.name] = true
    end
  end,
})

juchui:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and table.contains(player:getTableMark("@ofl__juchui_limit-turn"), card:getTypeString().."_char")
  end,
})

return juchui
