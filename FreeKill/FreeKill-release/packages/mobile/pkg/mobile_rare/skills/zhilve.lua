
local zhilve = fk.CreateSkill {
  name = "zhilve",
  max_branches_use_time = {
    ["zhilve_move"] = {
      [Player.HistoryPhase] = 1,
    },
    ["zhilve_slash"] = {
      [Player.HistoryPhase] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["zhilve"] = "知略",
  [":zhilve"] = "出牌阶段各限一次，你可以：1.移动场上的一张牌；2.摸一张牌并视为使用一张【杀】（不计入次数限制且无距离次数限制）。"..
  "你于一个阶段内第二次发动〖知略〗后，手牌上限+1并失去1点体力。",

  ["#zhilve"] = "知略：你可以执行一项",
  ["zhilve_move"] = "移动场上一张牌",
  ["zhilve_slash"] = "摸一张牌并视为使用【杀】",

  ["$zhilve1"] = "将者，上不制天，下不制地，中不制人。",
  ["$zhilve2"] = "料敌之计，明敌之意，因况反制。",
}

zhilve:addEffect("active", {
  anim_type = "offensive",
  prompt = "#zhilve",
  card_num = 0,
  min_target_num = 1,
  max_target_num = 2,
  interaction = function (self, player)
    local all_choices = { "zhilve_move", "zhilve_slash" }
    local choices = table.filter(all_choices, function (choice)
      return zhilve:withinBranchTimesLimit(player, choice, Player.HistoryPhase)
    end)
    return UI.ComboBox { choices = choices, all_choices = all_choices }
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    if self.interaction.data == "zhilve_move" then
      if #selected == 0 then
        return true
      elseif #selected == 1 then
        return table.find(selected[1]:getCardIds("ej"), function(id)
          return selected[1]:canMoveCardInBoardTo(to_select, id)
        end) or table.find(to_select:getCardIds("ej"), function(id)
          return to_select:canMoveCardInBoardTo(selected[1], id)
        end)
      end
    else
      return #selected == 0 and to_select ~= player and
        player:canUseTo(Fk:cloneCard("slash"), to_select, { bypass_distances = true, bypass_times = true })
    end
  end,
  feasible = function (self, player, selected, selected_cards)
    if self.interaction.data == "zhilve_move" then
      return #selected == 2
    elseif self.interaction.data == "zhilve_slash" then
      return #selected == 1
    end
  end,
  on_cost = function (self, player, data, extra_data)
    return { history_branch = self.interaction.data }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    if self.interaction.data == "zhilve_move" then
      room:askToMoveCardInBoard(player, {
        target_one = effect.tos[1],
        target_two = effect.tos[2],
        skill_name = zhilve.name,
      })
    else
      player:drawCards(1, zhilve.name)
      if not effect.tos[1].dead then
        room:useVirtualCard("slash", nil, player, effect.tos[1], zhilve.name, true)
      end
    end
    if not player.dead and player:usedSkillTimes(zhilve.name, Player.HistoryPhase) == 2 then
      room:addPlayerMark(player, MarkEnum.AddMaxCards, 1)
      room:loseHp(player, 1, zhilve.name)
    end
  end,
}, { check_skill_limit = true })

return zhilve
