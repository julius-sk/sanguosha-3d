
local tieji = fk.CreateSkill{
  name = "ty_m__tieji",
}

Fk:loadTranslationTable{
  ["ty_m__tieji"] = "铁骑",
  [":ty_m__tieji"] = "当你使用【杀】指定目标后，你可以令其本回合非锁定技失效，然后你进行判定，其需弃置一张与判定结果花色相同的牌，"..
  "否则其无法响应此【杀】。若此【杀】造成伤害，则不计次数。",

  ["#ty_m__tieji-invoke"] = "铁骑：是否对 %dest 发动“铁骑”，令其本回合非锁定技失效？",
  ["#ty_m__tieji-discard"] = "铁骑：弃置一张%arg牌，否则无法响应此【杀】",

  ["$ty_m__tieji1"] = "",
  ["$ty_m__tieji2"] = "",
}

tieji:addEffect(fk.TargetSpecified, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tieji.name) and
      data.card.trueName == "slash" and not data.to.dead
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = tieji.name,
      prompt = "#ty_m__tieji-invoke::"..data.to.id,
    }) then
      event:setCostData(self, {tos = {data.to}})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    room:addPlayerMark(to, "@@tieji-turn")
    room:addPlayerMark(to, MarkEnum.UncompulsoryInvalidity .. "-turn")
    if not data.use.extraUse then
      data.extra_data = data.extra_data or {}
      data.extra_data.ty_m__tieji = player
    end
    local judge = {
      who = player,
      reason = tieji.name,
      pattern = ".|.|^nosuit",
    }
    room:judge(judge)
    if not data.to.dead and judge.card and judge.card.suit ~= "nosuit" then
      if #room:askToDiscard(to, {
        max_num = 1,
        min_num = 1,
        include_equip = true,
        skill_name = self.name,
        cancelable = true,
        pattern = ".|.|"..judge.card:getSuitString(),
        prompt = "#ty_m__tieji-discard:::"..judge.card:getSuitString(true),
      }) == 0 then
        data:setDisresponsive(data.to)
      end
    end
  end,
})

tieji:addEffect(fk.CardUseFinished, {
  can_refresh = function (self, event, target, player, data)
    return target == player and data.card.trueName == "slash" and
      data.extra_data and data.extra_data.ty_m__tieji == player and
      data.damageDealt and not data.extraUse
  end,
  on_refresh = function (self, event, target, player, data)
    player:addCardUseHistory("slash", -1)
    data.extraUse = true
  end,
})

return tieji
