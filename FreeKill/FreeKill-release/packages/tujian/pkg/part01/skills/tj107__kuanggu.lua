-- General: tj107__shiweiyan (势魏延)  Skill: tj107__kuanggu (狂骨)
-- adapted from mobile/pkg/mobile_bingshi/skills/m_shi_kuanggu.lua (GPL-3.0)
local mShiKuanggu = fk.CreateSkill {
  name = "tj107__kuanggu",
  dynamic_desc = function(self, player)
    return player:getMark("tj107__kuanggu_upgrade") > 0 and "tj107__kuanggu2" or "tj107__kuanggu1"
  end,
}

Fk:loadTranslationTable{
  ["tj107__kuanggu"] = "狂骨",
  [":tj107__kuanggu"] = "一级：当你对距离1以内的一名角色造成伤害后，你可以选择一项：1.回复1点体力；2.摸一张牌。 二级：当你对距离1以内的一名角色造成伤害后，你可以选择一项：1.回复1点体力；2.摸一张牌。背水：弃置一张牌，然后你此阶段使用【杀】的次数+1。",

  [":tj107__kuanggu1"] = "当你对距离1以内的角色造成伤害后，你可以选择一项：1.回复1点体力；2.摸一张牌。",
  [":tj107__kuanggu2"] = "当你对距离1以内的角色造成伤害后，你可以选择一项：1.回复1点体力；2.摸一张牌。" ..
  "背水：弃置一张牌，然后你此阶段使用【杀】的次数+1。",

}

mShiKuanggu:addEffect(fk.Damage, {
  mute = true,
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      player:hasSkill(mShiKuanggu.name) and
      (data.extra_data or {}).kuangguCheck
  end,
  on_cost = function(self, event, target, player, data)
    ---@type string
    local skillName = mShiKuanggu.name
    local room = player.room
    local allChoices = { "draw1", "recover", "Cancel" }
    if player:getMark("tj107__kuanggu_upgrade") > 0 then
      table.insert(allChoices, 3, "beishui")
    end

    local choices = table.simpleClone(allChoices)
    if not player:isWounded() then
      table.remove(choices, 2)
    end
    local choice = room:askToChoice(
      player,
      {
        choices = choices,
        skill_name = skillName,
        all_choices = allChoices,
      }
    )
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = mShiKuanggu.name
    local room = player.room
    local choice = event:getCostData(self).choice

    local audioIndex = math.random(1, 2)
    if choice == "beishui" then
      audioIndex = math.random(5, 6)
    elseif player:getMark("tj107__kuanggu_upgrade") > 0 then
      audioIndex = math.random(3, 4)
    end
    player:broadcastSkillInvoke(skillName, audioIndex)
    room:notifySkillInvoked(player, skillName, "drawcard")

    if choice ~= "draw1" then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = skillName,
      }

      if not player:isAlive() then
        return false
      end
    end

    if choice ~= "recover" then
      player:drawCards(1, skillName)

      if not player:isAlive() then
        return false
      end
    end

    if choice == "beishui" then
      local cards = room:askToDiscard(
        player,
        {
          min_num = 1,
          max_num = 1,
          skill_name = skillName,
          include_equip = true,
          cancelable = false,
        }
      )

      if #cards > 0 then
        room:addPlayerMark(player, MarkEnum.SlashResidue .. "-phase", 1)
      end
    end
  end,
})

mShiKuanggu:addEffect(fk.BeforeHpChanged, {
  can_refresh = function(self, event, target, player, data)
    if data.damageEvent and player == data.damageEvent.from and player:compareDistance(target, 2, "<") then
      return true
    end
  end,
  on_refresh = function(self, event, target, player, data)
    data.damageEvent.extra_data = data.damageEvent.extra_data or {}
    data.damageEvent.extra_data.kuangguCheck = true
  end,
})

-- AI: back-water when hurt and holding a spare card plus a slash; otherwise heal when hurt, else draw
mShiKuanggu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices, player = ai.data[1], ai.player
    local slash = table.find(player:getCardIds("h"), function(id) return Fk:getCardById(id).trueName == "slash" end)
    if table.contains(choices, "beishui") and player:isWounded() and slash and #player:getCardIds("he") >= 2 then
      return { "beishui" }, 1
    end
    if table.contains(choices, "recover") then return { "recover" }, 1 end
    return { "draw1" }, 1
  end,
})

return mShiKuanggu
