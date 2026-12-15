local mimeng = fk.CreateSkill{
  name = "mimeng",
  tags = { Skill.Compulsory },
  dynamic_desc = function(self, player, lang)
    local num = math.max(0, player:getMark(self.name) - player:usedEffectTimes(self.name, Player.HistoryGame))
    return "mimeng_inner:"..num
  end,
}

Fk:loadTranslationTable{
  ["mimeng"] = "迷朦",
  [":mimeng"] = "锁定技，每局游戏限0次，你使用牌指定目标时，改为由神貂蝉指定任意名合法目标，此牌结算后神貂蝉摸一张牌。"..
  "你每回合首次对神貂蝉造成伤害后，本技能可发动次数+1。",

  [":mimeng_inner"] = "锁定技，每局游戏限{1}次，你使用牌指定目标时，改为由神貂蝉指定任意名合法目标，此牌结算后神貂蝉摸一张牌。"..
  "你每回合首次对神貂蝉造成伤害后，本技能可发动次数+1。",

  ["#mimeng-choose"] = "迷朦：为 %dest 使用的%arg重新指定%arg2个目标",

  ["$mimeng1"] = "",
  ["$mimeng2"] = "",
}

mimeng:addEffect(fk.TargetSpecifying, {
  anim_type = "negative",
  times = function(self, player)
    return player:getMark(mimeng.name) - player:usedEffectTimes(mimeng.name, Player.HistoryGame)
  end,
  can_trigger = function(self, event, target, player, data)
    if data.from == player and player:hasSkill(mimeng.name) and
      player:usedEffectTimes(mimeng.name, Player.HistoryGame) < player:getMark(mimeng.name) and
      data.firstTarget and-- data.card.type ~= Card.TypeEquip and
      player:getMark("mimeng_src-noclear") ~= 0 and not player:getMark("mimeng_src-noclear").dead then
      local room = player.room
      if table.contains({ "peach", "analeptic" }, data.card.trueName) then
        --FIXME: 这里实际上应为使用方法Ⅱ除外，目前判断不了，暂以没有处于濒死状态的角色来代替
        if table.find(room.alive_players, function(p)
          return p.dying
        end) then
          return false
        end
      elseif data.card.sub_type == Card.SubtypeDelayedTrick then
        --延时锦囊牌有意义不明的非转化条件，视为的情况待定
        if data.card:isVirtual() then
          return false
        end
      end
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local src = player:getMark("mimeng_src-noclear")
    data.extra_data = data.extra_data or {}
    data.extra_data.mimeng = data.extra_data.mimeng or {}
    table.insert(data.extra_data.mimeng, player)
    --装备牌不能修改目标
    if data.card.type == Card.TypeEquip then
      return
    end
    --牌面信息“使用目标”为“所有……”的牌不能修改目标
    if data.card.multiple_targets and data.card:getSkill(data.from):getMinTargetNum(data.from) == 0 then
      return
    end
    local targets
    if data.card.sub_type == Card.SubtypeDelayedTrick then
      --延时锦囊牌无牌面信息使用目标的限制
      targets = table.filter(room.alive_players, function(p)
        return not data.from:isProhibited(p, data.card)
      end)
    else
      targets = table.filter(room.alive_players, function(p)
        return not data.from:isProhibited(p, data.card) and data.card.skill:modTargetFilter(data.from, p, {}, data.card, {})
      end)
    end
    local x = #data.use.tos
    if #targets < x then
      return
    end
    local tos = room:askToChoosePlayers(src, {
      targets = targets,
      min_num = x,
      max_num = x,
      skill_name = mimeng.name,
      prompt = "#mimeng-choose::"..player.id..":"..data.card:toLogString()..":"..x,
      cancelable = false,
    })
    data:cancelAllTarget()
    data:addTarget(tos, {})
  end,
})

mimeng:addEffect(fk.CardUseFinished, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(mimeng.name) and data.extra_data and table.contains(data.extra_data.mimeng or {}, player) and
      player:getMark("mimeng_src-noclear") ~= 0 and not player:getMark("mimeng_src-noclear").dead
  end,
  on_use = function(self, event, target, player, data)
    local src = player:getMark("mimeng_src-noclear")
    if src == 0 or src.dead then return end
    src:drawCards(1, mimeng.name)
  end,
})

mimeng:addEffect(fk.Damage, {
  anim_type = "negative",
  can_trigger = function(self, event, target, player, data)
    return data.from == player and player:hasSkill(mimeng.name) and not data.to.dead and
      data.to == player:getMark("mimeng_src-noclear") and
      player:usedEffectTimes(self.name, Player.HistoryTurn) == 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(player, mimeng.name, 1)
  end,
})

return mimeng
