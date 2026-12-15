-- General: 神黄忠 (tj371__shenhuangzhong) / Skill: 裂穹 (tj371__lieqiong)
-- adapted from tenyear/pkg/tenyear_sp/skills/lieqiong.lua (FreeKill community package, GPL-3.0)
local tj371__lieqiong = fk.CreateSkill {
  name = "tj371__lieqiong",
}

Fk:loadTranslationTable{
  ["tj371__lieqiong"] = "裂穹",
  [":tj371__lieqiong"] = "当你对其他角色造成伤害后，你可以在以下部位中选择一个击伤（天冲仅在你本回合击伤已被击伤的角色时可选择）：力烽，令其随机弃置一半手牌（向上取整）；地机，令其下次受到的伤害+1直到其回合结束；中枢，令其使用的下张牌无效直到其回合结束；气海，令其不能使用或打出♥牌直到其回合结束；天冲，令其失去所有体力值，若其因此死亡，你加1点体力上限。",

  ["tj371__lieqiong_upper_limb"] = "力烽：令其随机弃置一半手牌（向上取整）",
  ["tj371__lieqiong_lower_limb"] = "地机：令其下次受到伤害+1直到其回合结束",
  ["tj371__lieqiong_chest"] = "中枢：令其使用下一张牌失效直到其回合结束",
  ["tj371__lieqiong_abdomen"] = "气海：令其不能使用<font color='red'>♥</font>牌直到其回合结束",
  ["tj371__lieqiong_head"] = "天冲：令其失去所有体力，若其死亡你加1体力上限",
  ["#tj371__lieqiong-choose"] = "裂穹：你可“击伤” %dest 的其中一个部位",
  ["@@tj371__lieqiong_lower_limb"] = "地机:受伤+1",
  ["@@tj371__lieqiong_chest"] = "中枢:牌无效",
  ["@@tj371__lieqiong_abdomen"] = "气海:禁<font color='red'>♥</font>",

}

tj371__lieqiong:addEffect(fk.Damage, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj371__lieqiong.name) and data.to ~= player and not data.to.dead
  end,
  on_cost = function (self, event, target, player, data)
    local room = player.room
    local choices = {
      "tj371__lieqiong_upper_limb",
      "tj371__lieqiong_lower_limb",
      "tj371__lieqiong_chest",
      "tj371__lieqiong_abdomen",
    }
    local to = data.to
    if table.contains(player:getTableMark("tj371__lieqiong_hitter-turn"), to.id) then
      table.insert(choices, 1, "tj371__lieqiong_head")
    end
    local results = room:askToChoices(player, {
      choices = choices,
      min_num = 1,
      max_num = 1,
      skill_name = tj371__lieqiong.name,
      prompt = "#tj371__lieqiong-choose::" .. to.id,
    })
    if #results > 0 then
      event:setCostData(self, {tos = {data.to}, choice = results[1]})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = data.to
    room:addTableMarkIfNeed(player, "tj371__lieqiong_hitter-turn", to.id)

    local choice = event:getCostData(self).choice
    if choice == "tj371__lieqiong_head" and to.hp > 0 then
      room:loseHp(to, to.hp, tj371__lieqiong.name)
      if to.dead then
        room:changeMaxHp(player, 1)
      end
    elseif choice == "tj371__lieqiong_upper_limb" then
      local cards = table.filter(to:getCardIds("h"), function (id)
        return not to:prohibitDiscard(id)
      end)
      if #cards > 0 then
        room:throwCard(room:tableRandomPick(cards, (to:getHandcardNum() + 1) // 2), tj371__lieqiong.name, to, to)
      end
    else
      room:setPlayerMark(to, "@@" .. choice, 1)
    end
  end,
})

tj371__lieqiong:addEffect(fk.TurnEnd, {
  late_refresh = true,
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    for _, name in ipairs({"@@tj371__lieqiong_lower_limb", "@@tj371__lieqiong_chest", "@@tj371__lieqiong_abdomen"}) do
      room:setPlayerMark(player, name, 0)
    end
  end,
})

tj371__lieqiong:addEffect(fk.CardUsing, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj371__lieqiong_chest") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj371__lieqiong_chest", 0)
    data:setNullified()
  end,
})

tj371__lieqiong:addEffect(fk.DamageInflicted, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@@tj371__lieqiong_lower_limb") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:setPlayerMark(player, "@@tj371__lieqiong_lower_limb", 0)
    data:changeDamage(1)
  end,
})

tj371__lieqiong:addEffect("prohibit", {
  prohibit_use = function(self, player, card)
    return card and player:getMark("@@tj371__lieqiong_abdomen") > 0 and card.suit == Card.Heart
  end,
  prohibit_response = function(self, player, card)
    return card and player:getMark("@@tj371__lieqiong_abdomen") > 0 and card.suit == Card.Heart
  end,
})

-- 只击伤敌人：天冲（可选时）> 手牌多就力烽 > 地机
tj371__lieqiong:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local to = ai.room:getPlayerById(tonumber((ai.data[6] or ""):split(":")[3]) or 0)
    if not (to and ai:isEnemy(to)) then return {}, 0 end
    if table.contains(choices, "tj371__lieqiong_head") then return { "tj371__lieqiong_head" }, 1 end
    if to:getHandcardNum() >= 3 then return { "tj371__lieqiong_upper_limb" }, 1 end
    return { "tj371__lieqiong_lower_limb" }, 1
  end,
})

return tj371__lieqiong
