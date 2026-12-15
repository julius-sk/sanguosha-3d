local chongxu = fk.CreateSkill {
  name = "mini__chongxu",
}

Fk:loadTranslationTable {
  ["mini__chongxu"] = "冲虚",
  [":mini__chongxu"] = "准备阶段，你可以选择至多两项：1.升级〖妙剑〗；2.升级〖莲华〗；3.摸两张牌。若仅选择了一项，你摸两张牌。",

  ["#mini__chongxu-choice"] = "冲虚：选择至多两项，若仅选择了一项，摸两张牌",
  ["#mini__chongxu-choice_one"] = "是否发动〖冲虚〗摸两张牌，然后摸两张牌？",
  ["mini__chongxu_c1"] = "升级〖妙剑〗",
  ["mini__chongxu_c2"] = "升级〖莲华〗",
  ["mini__chongxu_c3"] = "摸两张牌",

  ["$mini__chongxu1"] = "阳炁冲三关，斩尸除阴魔。",
  ["$mini__chongxu2"] = "蒲团清静坐，神归了道真。",
}

chongxu:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return player == target and player:hasSkill(chongxu.name) and player.phase == Player.Start
  end,
  on_cost = function (self, event, target, player, data)
    local all_choices = {"mini__chongxu_c1", "mini__chongxu_c2", "mini__chongxu_c3"}
    local choices = table.simpleClone(all_choices)
    if not (player:hasSkill("lianhuas", true) and player:getMark("lianhuas") < 2) then
      table.remove(choices, 2)
    end
    if not (player:hasSkill("miaojian", true) and player:getMark("miaojian") < 2) then
      table.remove(choices, 1)
    end
    local res = { "mini__chongxu_c3" }
    if #choices > 1 then
      res = player.room:askToChoices(player, {
        choices = choices,
        skill_name = chongxu.name,
        min_num = 1,
        max_num = 2,
        prompt = "#mini__chongxu-choice",
        all_choices = all_choices,
        cancelable = true,
      })
    elseif not player.room:askToSkillInvoke(player, {
        skill_name = chongxu.name,
        prompt = "#mini__chongxu-choice_one",
      }) then
      res = {}
    end
    if #res > 0 then -- 依赖于 askToChoices cancelble为true时取消为{}
      table.sort(res)
      event:setCostData(self, { choices = res })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local choices = event:getCostData(self).choices ---@type string[]
    local room = player.room
    for _, c in ipairs(choices) do
      if c == "mini__chongxu_c1" then
        room:addPlayerMark(player, "miaojian", 1)
      elseif c == "mini__chongxu_c2" then
        room:addPlayerMark(player, "lianhuas", 1)
      elseif c == "mini__chongxu_c3" then
        player:drawCards(2, chongxu.name)
      end
    end
    if #choices == 1 then
      player:drawCards(2, chongxu.name)
    end
  end,
})

return chongxu
