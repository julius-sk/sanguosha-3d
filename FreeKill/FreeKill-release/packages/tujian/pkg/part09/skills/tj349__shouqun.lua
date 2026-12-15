-- General: 木鹿大王 (tj349__muludawang) / Skill: 兽群
-- adapted from tenyear/pkg/tenyear_huicui/skills/shouqun.lua
local shouqun = fk.CreateSkill {
  name = "tj349__shouqun",
  related_skills = { "tj349__yuxiang" },
}

Fk:loadTranslationTable{
  ["tj349__shouqun"] = "兽群",
  [":tj349__shouqun"] = "摸牌阶段，你可以改为展示牌堆顶你的体力上限张牌，并选择一项：1.获得其中的坐骑牌、锦囊牌、【杀】和【酒】，然后你体力上限+1（不能超过初始上限）；2.获得所有展示牌，然后直到你的下回合开始，你获得“驭象”且每次受到火焰伤害后，体力上限-1。",

  ["#tj349__shouqun-invoke"] = "兽群：你可以放弃摸牌，亮出%arg张牌并选择一项",
  ["tj349__shouqun_obtain"] = "获得其中的坐骑牌、锦囊牌、【杀】和【酒】",
  ["tj349__shouqun_yuxiang"] = "获得所有亮出牌，获得技能“驭象”",

}

shouqun:addEffect(fk.EventPhaseStart, {
  anim_type = "drawcard",
  can_trigger = function (self, event, target, player, data)
    return
      target == player and
      player.phase == Player.Draw and
      not data.phase_end and
      player:hasSkill(shouqun.name)
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(
      player,
      { skill_name = shouqun.name, prompt = "#tj349__shouqun-invoke:::" .. player.maxHp }
    )
  end,
  on_use = function (self, event, target, player, data)
    ---@type string
    local skillName = shouqun.name
    local room = player.room
    data.phase_end = true

    local toDisplay = room:getNCards(player.maxHp)
    room:turnOverCardsFromDrawPile(player, toDisplay, skillName)
    room:delay(2000)
    if not player:isAlive() then
      return false
    end

    local choice = room:askToChoice(
      player,
      {
        choices = { "tj349__shouqun_obtain", "tj349__shouqun_yuxiang" },
        skill_name = skillName,
      }
    )

    if choice == "tj349__shouqun_obtain" then
      local toObtain = table.filter(toDisplay, function(id)
        local card = Fk:getCardById(id)
        return
          card.type == Card.TypeTrick or
          card.sub_type == Card.SubtypeOffensiveRide or card.sub_type == Card.SubtypeDefensiveRide or
          table.contains({ "slash", "analeptic" }, card.trueName)
      end)

      if #toObtain == 0 then
        return false
      end

      room:obtainCard(player, toObtain, true, fk.ReasonPrey, player, skillName)
      local initialHp = player:getMark("tj349__shouqun_initial_hp")
      if player.maxHp < initialHp then
        room:changeMaxHp(player, 1)
      end
    else
      room:obtainCard(player, toDisplay, true, fk.ReasonPrey, player, skillName)
      room:setPlayerMark(player, "tj349__shouqun_yuxiang", 1)
      -- the tujian general owns 驭象 natively: only remove it later if it was granted here
      if not player:hasSkill("tj349__yuxiang", true) then
        room:setPlayerMark(player, "tj349__shouqun_granted", 1)
        room:handleAddLoseSkills(player, "tj349__yuxiang")
      end
    end

    room:cleanProcessingArea(toDisplay, skillName)
  end,
})

shouqun:addEffect(fk.Damaged, {
  anim_type = "negative",
  is_delay_effect = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and data.damageType == fk.FireDamage and player:getMark("tj349__shouqun_yuxiang") > 0
  end,
  on_use = function (self, event, target, player, data)
    player.room:changeMaxHp(player, -1)
  end,
})

shouqun:addEffect(fk.TurnStart, {
  priority = 2,
  is_delay_effect = true,
  mute = true,
  can_trigger = function (self, event, target, player, data)
    return target == player and player:getMark("tj349__shouqun_yuxiang") > 0
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj349__shouqun_yuxiang", 0)
    if player:getMark("tj349__shouqun_granted") > 0 then
      room:setPlayerMark(player, "tj349__shouqun_granted", 0)
      room:handleAddLoseSkills(player, "-tj349__yuxiang")
    end
  end,
})

shouqun:addAcquireEffect(function (self, player)
  if player:getMark("tj349__shouqun_initial_hp") == 0 then
    player.room:setPlayerMark(player, "tj349__shouqun_initial_hp", player.maxHp)
  end
end)

-- AI: reveal maxHp cards instead of drawing 2 when maxHp >= 3 (or 2 with a lost max HP to win back)
shouqun:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local p = ai.player
    return p.maxHp >= 3 or (p.maxHp >= 2 and p.maxHp < p:getMark("tj349__shouqun_initial_hp"))
  end,
})

-- AI: option 1 only when it keeps almost everything and restores max HP; otherwise take all cards
shouqun:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local p = ai.player
    local shown = ai.room.processing_area or {}
    local keep = #table.filter(shown, function(id)
      local card = Fk:getCardById(id)
      return card.type == Card.TypeTrick or card.sub_type == Card.SubtypeOffensiveRide or
        card.sub_type == Card.SubtypeDefensiveRide or table.contains({ "slash", "analeptic" }, card.trueName)
    end)
    if keep > 0 and p.maxHp < p:getMark("tj349__shouqun_initial_hp") and keep >= #shown - 1 then
      return { "tj349__shouqun_obtain" }, 1
    end
    return { "tj349__shouqun_yuxiang" }, 1
  end,
})

shouqun:addLoseEffect(function (self, player, isDeath)
  if isDeath and player:getMark("tj349__shouqun_granted") > 0 then
    player.room:handleAddLoseSkills(player, "-tj349__yuxiang")
  end
end)

return shouqun
