local hezong = fk.CreateSkill {
  name = "mini__hezong",
  max_branches_use_time = {
    ["slash"] = {
      [Player.HistoryPhase] = 1
    },
    ["jink"] = {
      [Player.HistoryPhase] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["mini__hezong"] = "合纵",
  [":mini__hezong"] = "出牌阶段各限一次，你可以令一名角色：1.从手牌中使用一张非转化、非虚拟的【杀】（无距离次数限制）；2.重铸手牌中所有【闪】。"..
  "然后若其因此失去了牌，你可以令其摸一张牌。",

  ["#mini__hezong"] = "合纵：令一名角色执行一项，若其失去手牌则可以令其摸一张牌",
  ["mini__hezong_slash"] = "从手牌中使用一张【杀】",
  ["mini__hezong_jink"] = "重铸手牌中所有【闪】",
  ["#mini__hezong-slash"] = "合纵：你可以从手牌使用一张【杀】",
  ["#mini__hezong-draw"] = "合纵：是否令 %dest 摸一张牌？",

  ["$mini__hezong1"] = "合众弱以攻一强，此为破曹之策也。",
  ["$mini__hezong2"] = "孙刘分则为弱，合则无往不利。",
}

hezong:addEffect("active", {
  anim_type = "support",
  prompt = "#mini__hezong",
  card_num = 0,
  target_num = 1,
  interaction = function(self, player)
    local choices = {}
    if hezong:withinBranchTimesLimit(player, "slash", Player.HistoryPhase) then
      table.insert(choices, "mini__hezong_slash")
    end
    if hezong:withinBranchTimesLimit(player, "jink", Player.HistoryPhase) then
      table.insert(choices, "mini__hezong_jink")
    end
    return UI.ComboBox { choices = choices, all_choices = { "mini__hezong_slash", "mini__hezong_jink" } }
  end,
  can_use = function(self, player)
    return hezong:withinBranchTimesLimit(player, "slash", Player.HistoryPhase) or
      hezong:withinBranchTimesLimit(player, "jink", Player.HistoryPhase)
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected)
    return #selected == 0 and self.interaction.data ~= nil and not player:isKongcheng()
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local target = effect.tos[1]
    local choice = string.sub(self.interaction.data, 14)
    player:addSkillBranchUseHistory(hezong.name, choice, 1)
    local yes = false
    if choice == "slash" then
      local use = room:askToUseRealCard(target, {
        pattern = "slash|.|.|hand",
        skill_name = hezong.name,
        prompt = "#mini__hezong-slash",
        cancelable = true,
        extra_data = {
          bypass_distances = true,
          bypass_times = true,
          extraUse = true,
        }
      })
      if use then
        yes = true
      end
    elseif choice == "jink" then
      local cards = table.filter(target:getCardIds("h"), function (id)
        return Fk:getCardById(id).trueName == "jink"
      end)
      if #cards > 0 then
        yes = true
        room:recastCard(cards, target, hezong.name)
      end
    end
    if yes and not player.dead and not target.dead and
      room:askToSkillInvoke(player, {
        skill_name = hezong.name,
        prompt = "#mini__hezong-draw::"..target.id,
      }) then
      target:drawCards(1, hezong.name)
    end
  end,
})

return hezong
