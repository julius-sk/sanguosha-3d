
local duliang = fk.CreateSkill {
  name = "ofl__duliang",
}

Fk:loadTranslationTable{
  ["ofl__duliang"] = "督粮",
  [":ofl__duliang"] = "出牌阶段限一次，你可以获得一名其他角色一张手牌，然后选择一项："..
  "1.其下个摸牌阶段多摸一张牌；2.该角色进行判定，若结果为红色，其摸两张牌。",

  ["#ofl__duliang"] = "督粮：获得一名角色一张手牌，然后令其下个摸牌阶段多摸一张牌或令其判定",
  ["ofl__duliang_draw"] = "其下个摸牌阶段额外摸一张牌",
  ["ofl__duliang_judge"] = "其判定，若为红色其摸两张牌",
  ["#ofl__duliang-choice"] = "督粮：选择令 %dest 执行的一项",
  ["@ofl__duliang"] = "督粮",

  ["$ofl__duliang1"] = "",
  ["$ofl__duliang2"] = "",
}

duliang:addEffect("active", {
  anim_type = "support",
  prompt = "#ofl__duliang",
  card_num = 0,
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(duliang.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return #selected == 0 and to_select ~= player and not to_select:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local card = room:askToChooseCard(player, {
      target = target,
      flag = "h",
      skill_name = duliang.name,
    })
    room:obtainCard(player, card, false, fk.ReasonPrey, player, duliang.name)
    if player.dead or target.dead then return end
    local choice = room:askToChoice(player, {
      choices = { "ofl__duliang_draw", "ofl__duliang_judge" },
      skill_name = duliang.name,
      prompt = "#ofl__duliang-choice::" .. target.id,
    })
    if choice == "ofl__duliang_draw" then
      room:addPlayerMark(target, "@ofl__duliang", 1)
    else
      local judge = {
        who = target,
        reason = duliang.name,
        pattern = ".|.|red",
      }
      room:judge(judge)
      if judge:matchPattern() and not target.dead then
        target:drawCards(2, duliang.name)
      end
    end
  end,
})

duliang:addEffect(fk.DrawNCards, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player:getMark("@ofl__duliang") > 0
  end,
  on_refresh = function(self, event, target, player, data)
    data.n = data.n + player:getMark("@ofl__duliang")
    player.room:setPlayerMark(player, "@ofl__duliang", 0)
  end,
})

return duliang
