-- General: 曹婴 (tj051__caoying)
-- Skill: 伏间 (tj051__fujian)
-- original (view-cards idiom from ol/pkg/qifu/skills/fujian.lua, GPL-3.0)
local fujian = fk.CreateSkill{
  name = "tj051__fujian",
}

Fk:loadTranslationTable{
  ["tj051__fujian"] = "伏间",
  [":tj051__fujian"] = "其他角色于其回合内对另一名角色造成伤害后，你可以随机观看伤害来源两张手牌，若其中有【杀】你对其使用之，此技能重置且本轮失效；若没有【杀】，则下次发动此技能时观看数量+1。",

  ["#tj051__fujian-invoke"] = "伏间：你可以随机观看 %dest 的%arg张手牌，若其中有【杀】你对其使用之",
  ["@tj051__fujian"] = "伏间+",
}

fujian:addEffect(fk.Damage, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target and target ~= player and player:hasSkill(fujian.name) and
      player.room.current == target and data.to ~= target and
      not target.dead and not target:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    if room:askToSkillInvoke(player, {
      skill_name = fujian.name,
      prompt = "#tj051__fujian-invoke::"..target.id..":"..(2 + player:getMark("@tj051__fujian")),
    }) then
      event:setCostData(self, { tos = { target } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 2 + player:getMark("@tj051__fujian")
    local hand = target:getCardIds("h")
    local cards = room:tableRandomPick(hand, math.min(n, #hand))
    room:viewCards(player, {
      cards = cards,
      skill_name = fujian.name,
      prompt = "$ViewCardsFrom:"..target.id,
    })
    local slashes = table.filter(cards, function (id)
      return Fk:getCardById(id).trueName == "slash"
    end)
    if #slashes == 0 then
      room:addPlayerMark(player, "@tj051__fujian", 1)
      return
    end
    -- reset the viewing count and disable the skill for the rest of this round
    room:setPlayerMark(player, "@tj051__fujian", 0)
    room:invalidateSkill(player, fujian.name, "-round")
    for _, id in ipairs(slashes) do
      if player.dead or target.dead then break end
      local card = Fk:getCardById(id)
      if table.contains(target:getCardIds("h"), id) and not player:prohibitUse(card) and
        not player:isProhibited(target, card) then
        room:useCard{
          from = player,
          tos = { target },
          card = card,
          extraUse = true,
        }
      end
    end
  end,
})

-- AI：只对敌方伤害来源发动（若有【杀】会对其使用）
fujian:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return fujian
