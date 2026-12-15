
local juejin = fk.CreateSkill {
  name = "ofl__juejin",
  tags = { Skill.Permanent, Skill.Limited },
  dynamic_desc = function (self, player, lang)
    if player:getMark("ofl__juejin_update") > 0 then
      return "ofl__juejin_update"
    end
  end,
  max_branches_use_time = {
    ["main"] = {
      [Player.HistoryGame] = 1,
    },
  },
}

Fk:loadTranslationTable{
  ["ofl__juejin"] = "绝烬",
  [":ofl__juejin"] = "持恒技，限定技，出牌阶段或当你进入濒死状态时，你可以选择X项（X为你脱离濒死状态的次数且至多为4）："..
  "1.回复X点体力；2.摸X张牌；3.手牌上限+X；4.对一名其他角色造成X点火焰伤害。然后你可以发动一次〖回天〗。<br>"..
  "当你濒死状态结算结束后，若你未发动此技能执行过选项，你减1点体力上限并回复1点体力，修改描述中的“手牌上限+X”为“体力上限+X”。",

  [":ofl__juejin_update"] = "持恒技，限定技，出牌阶段或当你进入濒死状态时，你可以选择X项（X为你脱离濒死状态的次数且至多为4）："..
  "1.回复X点体力；2.摸X张牌；3.体力上限+X；4.对一名其他角色造成X点火焰伤害。然后你可以发动一次〖回天〗。<br>"..
  "当你濒死状态结算结束后，若你未发动此技能执行过选项，你减1点体力上限并回复1点体力。",

  ["#ofl__juejin"] = "绝烬：你可以选择执行X项（X为%arg）",
  ["ofl__juejin_recover"] = "回复X点体力",
  ["ofl__juejin_draw"] = "摸X张牌",
  ["ofl__juejin_maxcards"] = "手牌上限+X",
  ["ofl__juejin_damage"] = "对一名其他角色造成X点火焰伤害",
  ["ofl__juejin_maxhp"] = "体力上限+X",
  ["#ofl__juejin-choose"] = "绝烬：对一名其他角色造成%arg点火焰伤害",

  ["$ofl__juejin1"] = "思故国血泪难干，望红尘犹念苍生！",
  ["$ofl__juejin2"] = "雨破云山重翳，终还海晏河清！",
}

juejin:addEffect("active", {
  anim_type = "big",
  prompt = function(self, player)
    return "#ofl__juejin:::" .. player:getMark(juejin.name)
  end,
  card_num = 0,
  target_num = 0,
  interaction = function(self, player)
    local choices = { "ofl__juejin_recover", "ofl__juejin_draw", "ofl__juejin_maxcards", "ofl__juejin_damage" }
    if player:getMark("ofl__juejin_update") > 0 then
      choices[3] = "ofl__juejin_maxhp"
    end
    return UI.CheckBox {
      choices = choices,
      min_num = player:getMark(juejin.name),
      max_num = player:getMark(juejin.name),
    }
  end,
  can_use = function(self, player)
    return juejin:withinBranchTimesLimit(player, "main", Player.HistoryGame) and player:getMark(juejin.name) > 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  feasible = function(self, player, selected, selected_cards, card)
    return #(self.interaction.data or {}) > 0
  end,
  on_cost = function (self, player, data, extra_data)
    return { history_branch = "main" }
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local choices = self.interaction.data
    local n = player:getMark(juejin.name)
    if table.contains(choices, "ofl__juejin_recover") then
      room:recover{
        who = player,
        num = n,
        skillName = juejin.name,
        recoverBy = player,
      }
      if player.dead then return end
    end
    if table.contains(choices, "ofl__juejin_draw") then
      player:drawCards(n, juejin.name)
      if player.dead then return end
    end
    if table.contains(choices, "ofl__juejin_maxcards") then
      room:addPlayerMark(player, MarkEnum.AddMaxCards, n)
      if player.dead then return end
    end
    if table.contains(choices, "ofl__juejin_maxhp") then
      room:changeMaxHp(player, n)
      if player.dead then return end
    end
    if table.contains(choices, "ofl__juejin_damage") and #room:getOtherPlayers(player, false) > 0 then
      local to = room:askToChoosePlayers(player, {
        min_num = 1,
        max_num = 1,
        targets = room:getOtherPlayers(player, false),
        skill_name = juejin.name,
        prompt = "#ofl__juejin-choose:::"..n,
        cancelable = false,
      })[1]
      room:damage{
        from = player,
        to = to,
        damage = n,
        damageType = fk.FireDamage,
        skillName = juejin.name,
      }
      if player.dead then return end
    end
    if room:askToSkillInvoke(player, {
      skill_name = "ofl__huitian",
      prompt = "#ofl__huitian-invoke",
    }) then
      local skill = Fk.skills["ofl__huitian"] --[[@as TriggerSkill]]
      room:addSkill(skill)
      player:addSkillUseHistory("ofl__huitian", 1)
      local event = fk.EventPhaseStart:new(room, player, {})
      skill:use(event, player, player, {})
    end
  end,
})

juejin:addEffect(fk.EnterDying, {
  anim_type = "big",
  can_trigger = function (self, event, target, player, data)
    return target == player and player:hasSkill(juejin.name) and
      juejin:withinBranchTimesLimit(player, "main", Player.HistoryGame) and player:getMark(juejin.name) > 0
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local success, dat = room:askToUseActiveSkill(player, {
      skill_name = juejin.name,
      prompt = "#ofl__juejin:::"..player:getMark(juejin.name),
      skip = true,
    })
    if success and dat then
      event:setCostData(self, { choices = dat.interaction, history_branch = "main" })
      return true
    end
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local skill = Fk.skills[juejin.name] --[[@as ActiveSkill]]
    skill.interaction = skill.interaction or {}
    skill.interaction.data = event:getCostData(self).choices
    skill:onUse(room, {
      from = player,
      tos = {},
    })
  end,
})

juejin:addEffect(fk.AfterDying, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(juejin.name) and
      juejin:withinBranchTimesLimit(player, "main", Player.HistoryGame)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:broadcastSkillInvoke(juejin.name)
    room:notifySkillInvoked(player, self.name, "support")
    room:setPlayerMark(player, "ofl__juejin_update", 1)
    room:changeMaxHp(player, -1)
    if not player.dead then
      room:recover{
        who = player,
        num = 1,
        skillName = juejin.name,
        recoverBy = player,
      }
    end
  end,

  can_refresh = function (self, event, target, player, data)
    return target == player and player:hasSkill(juejin.name, true) and
      player:getMark(juejin.name) < 4
  end,
  on_refresh = function (self, event, target, player, data)
    player.room:addPlayerMark(player, juejin.name, 1)
  end,
})

juejin:addAcquireEffect(function (self, player, is_start, src)
  if not is_start then
    local room = player.room
    local n = #room.logic:getEventsOfScope(GameEvent.Dying, 4, function (e)
      return e.data.who == player
    end, Player.HistoryGame)
    room:setPlayerMark(player, juejin.name, n)
  end
end)

return juejin
