local zenhui = fk.CreateSkill{
  name = "mini_ex__zenhui",
}

Fk:loadTranslationTable{
  ["mini_ex__zenhui"] = "谮毁",
  [":mini_ex__zenhui"] = "出牌阶段限一次，当你使用【杀】或普通锦囊牌指定唯一目标时，你可以选择另一名能成为此牌合法目标的角色并选择一项："..
  "1.获得其一张牌，然后其代替你成为此牌的使用者；2.令其也成为此牌的目标。",

  ["#mini_ex__zenhui-choose"] = "谮毁：选择一名能成为%arg的目标的角色",
  ["@mini_ex__zenhui-choice"] = "谮毁：选择一项令%dest执行",
  ["mini_ex__zenhui_1"] = "获得其一张牌并令其成为使用者",
  ["mini_ex__zenhui_2"] = "令其也成为此牌的目标",

  ["$mini_ex__zenhui1"] = "汝不急去，后者为粮。",
  ["$mini_ex__zenhui2"] = "凡使十二神追一凶，赫汝躯，拉汝干。",
}

zenhui:addEffect(fk.TargetSpecifying, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(zenhui.name) and
      player:usedSkillTimes(zenhui.name, Player.HistoryPhase) < 1 and
      (data.card.trueName == "slash" or data.card:isCommonTrick()) and data.firstTarget and
      #data.use.tos == 1 and #data:getExtraTargets({bypass_times = true}) > 0
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local tos = room:askToChoosePlayers(player, {
      targets = data:getExtraTargets({bypass_times = true}),
      min_num = 1,
      max_num = 1,
      prompt = "#mini_ex__zenhui-choose:::"..data.card:toLogString(),
      skill_name = zenhui.name,
      cancelable = true,
      no_indicate = true,
    })
    if #tos > 0 then
      local to = tos[1]
      local choices = {"mini_ex__zenhui_2::" .. to.id, "Cancel"}
      if not to:isNude() then
        table.insert(choices, "mini_ex__zenhui_1::" .. to.id)
      end
      local choice = room:askToChoice(player, {
        choices = choices,
        skill_name = zenhui.name,
        prompt = "@mini_ex__zenhui-choice::" .. to.id,
        all_choices = {"mini_ex__zenhui_1::" .. to.id, "mini_ex__zenhui_2::" .. to.id, "Cancel"}
      })
      if choice == "Cancel" then return false end
      event:setCostData(self, {tos = tos, choice = choice:split(":")[1]})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local choice = event:getCostData(self).choice
    if choice:startsWith("mini_ex__zenhui_1") then
      room:notifySkillInvoked(player, zenhui.name, "control", {to.id})
      player:broadcastSkillInvoke(zenhui.name, 1)
      local card = room:askToChooseCard(player, {
        target = to,
        flag = "he",
        skill_name = zenhui.name
      })
      room:obtainCard(player, card, false, fk.ReasonPrey, player, zenhui.name)
      data.from = to
    else
      room:notifySkillInvoked(player, zenhui.name, "offensive", {to})
      player:broadcastSkillInvoke(zenhui.name, 2)
      data:addTarget(to)
    end
  end,
})

return zenhui
