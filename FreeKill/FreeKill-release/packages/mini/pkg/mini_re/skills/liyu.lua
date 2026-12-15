local liyu = fk.CreateSkill {
  name = "mini_mou__liyu",
}

Fk:loadTranslationTable{
  ["mini_mou__liyu"] = "利驭",
  [":mini_mou__liyu"] = "当你使用【杀】对其他角色造成伤害后，你可以获得其区域里至多等同于伤害数张牌，然后其摸一张牌。" ..
  "若你与其共因此获得了全部类别的牌，其选择一项：1.令你视为对由其指定的另一名其他角色使用一张【决斗】；" ..
  "2.其获得技能<a href=':wushuang'>〖无双〗</a>直到其下个回合结束。",

  ["#mini_mou__liyu-prey"] = "利驭：选择 %dest 的至多%arg张区域里的牌获得，然后其摸一张牌（0牌确定则取消）",

  ["$mini_mou__liyu1"] = "吾乃千里之骥，当受万金之封！",
  ["$mini_mou__liyu2"] = "且为一时之利，许汝驱驰又如何？",
  ["$mini_mou__liyu3"] = "吾自肆意天性，岂会为尔等所束？",
  ["$mini_mou__liyu4"] = "汝欲以利羁我，吾又岂甘为求驯之兽！",
  ["$mini_mou__liyu5"] = "赤兔龙驹，自当配我这般英雄！",
}

liyu:addEffect(fk.Damage, {
  anim_type = "offensive",
  audio_index = { 1, 2 },
  can_trigger = function (self, event, target, player, data)
    return
      target == player and
      player:hasSkill(liyu.name) and
      data.to ~= player and
      data.card and
      data.card.trueName == "slash" and
      not data.to:isAllNude() and
      data.to:isAlive()
  end,
  on_cost = function(self, event, target, player, data)
    local cards = player.room:askToChooseCards(
      player,
      {
        min = 0,
        max = data.damage,
        target = data.to,
        flag = "hej",
        prompt = "#mini_mou__liyu-prey::" .. data.to.id .. ":" .. data.damage,
        skill_name = liyu.name,
        cancelable = true,
      }
    )

    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = liyu.name
    local room = player.room
    local cards = event:getCostData(self).cards or {}
    room:obtainCard(player, cards, nil, fk.ReasonPrey, player, skillName)

    local victim = data.to
    if not victim:isAlive() then
      return false
    end

    local cardsDrawn = victim:drawCards(1, skillName)
    if not victim:isAlive() then
      return false
    end

    table.insertTable(cards, cardsDrawn)
    local types = {}
    for _, id in ipairs(cards) do
      table.insertIfNeed(types, Fk:getCardById(id).type)
      if #types > 2 then
        break
      end
    end

    if #types > 2 then
      local choices = { "mou__liyu_duel:" .. player.id, "mou__liyu_wushuang" }
      local duelTargets = {}
      local duel = Fk:cloneCard("duel")
      for _, p in ipairs(room:getOtherPlayers(victim, false)) do
        if p ~= player and player:canUseTo(duel, p) then
          table.insert(duelTargets, p)
        end
      end

      if #duelTargets == 0 then
        table.remove(choices, 1)
      end

      local choice = room:askToChoice(
        victim,
        {
          choices = choices,
          skill_name = skillName,
          all_choices = { "mou__liyu_duel:" .. player.id, "mou__liyu_wushuang" },
        }
      )

      if choice:startsWith("mou__liyu_duel") then
        player:broadcastSkillInvoke(skillName, math.random(3, 4))
        local tos = room:askToChoosePlayers(
          victim,
          {
            min_num = 1,
            max_num = 1,
            targets = duelTargets,
            skill_name = skillName,
            prompt = "#mou__liyu-duel:" .. player.id,
            cancelable = false,
          }
        )

        room:useCard{
          from = player,
          tos = tos,
          card = duel,
          extraUse = false,
        }
      elseif not victim:hasSkill("wushuang", true) then
        player:broadcastSkillInvoke(skillName, 5)
        room:setPlayerMark(victim, "mou__liyu_wushuang_record", 1)
        room:handleAddLoseSkills(victim, "wushuang")
      end
    end
  end,
})

local spec = {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("mou__liyu_wushuang_record") ~= 0
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "mou__liyu_wushuang_record", 0)
    room:handleAddLoseSkills(player, "-wushuang")
  end,
}
liyu:addEffect(fk.TurnEnd, spec)
liyu:addEffect(fk.BuryVictim, spec)

return liyu
