-- General: 谋葛玄 (tj238__mougexuan) / Skill: 敕鬼 (tj238__chigui)
-- 图鉴原创
local chigui = fk.CreateSkill {
  name = "tj238__chigui",
}

Fk:loadTranslationTable{
  ["tj238__chigui"] = "敕鬼",
  [":tj238__chigui"] = "当你使用伤害牌或转化牌时，你可令其中一个目标获得1个“敕”标记。有“敕”标记的角色使用基本牌或锦囊牌指定单一目标后，移去一个“敕”，然后目标改为随机一名角色。若随机的目标与原本目标相同，则失去1点体力并结束自己的出牌阶段。",

  ["#tj238__chigui-choose"] = "敕鬼：你可以令%arg的一个目标获得1个“敕”标记",
  ["@tj238__chigui_chi"] = "敕",
  ["#tj238__chigui_log"] = "%from 的“敕”发作，%arg 的目标改为 %to",
}

chigui:addEffect(fk.CardUsing, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if target ~= player or not player:hasSkill(chigui.name) then return end
    local card = data.card
    local converted = card:isVirtual() or Fk:getCardById(card.id, true).name ~= card.name
    return (card.is_damage_card or converted) and
      table.find(data.tos, function(p) return not p.dead end) ~= nil
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = table.filter(data.tos, function(p) return not p.dead end),
      min_num = 1, max_num = 1, skill_name = chigui.name,
      prompt = "#tj238__chigui-choose:::" .. data.card:toLogString(), cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:addPlayerMark(event:getCostData(self).tos[1], "@tj238__chigui_chi", 1)
  end,
})

-- “敕”的效果跟着标记走，不要求葛玄仍在场。时机取「目标确定后、生效前」，这样改目标才有意义
chigui:addEffect(fk.AfterCardTargetDeclared, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and player:getMark("@tj238__chigui_chi") > 0 and
      (data.card.type == Card.TypeBasic or data.card.type == Card.TypeTrick) and #data.tos == 1
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:removePlayerMark(player, "@tj238__chigui_chi", 1)
    local orig = data.tos[1]
    -- 用户裁定（2026-12-12）：参考十周年卞喜「敦袭」——只在该牌的合法目标里随机；
    -- 随机到原目标时，等此牌结算完再失去体力并结束出牌阶段；没有任何合法目标则此牌没有目标。
    local targets = table.filter(room.alive_players, function(p)
      return not player:isProhibited(p, data.card) and
        (data.card.sub_type == Card.SubtypeDelayedTrick or
        data.card.skill:modTargetFilter(player, p, {}, data.card, data.extra_data))
    end)
    if #targets == 0 then
      data:removeAllTargets()
      return
    end
    local to = table.random(targets)
    if to == orig then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj238__chigui_same = data.extra_data.tj238__chigui_same or {}
      table.insert(data.extra_data.tj238__chigui_same, player.id)
    else
      data:removeTarget(orig)
      data:addTarget(to)
      room:sendLog{ type = "#tj238__chigui_log", from = player.id, to = { to.id }, arg = data.card:toLogString() }
      room:doIndicate(player, { to })
    end
  end,
})

chigui:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return target == player and not player.dead and data.extra_data and data.extra_data.tj238__chigui_same and
      table.contains(data.extra_data.tj238__chigui_same, player.id)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:loseHp(player, 1, chigui.name)
    if not player.dead and player.phase == Player.Play then
      player:endPlayPhase()
    end
  end,
})

-- AI：只给敌人上“敕”
chigui:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) then return { p }, 1 end
    end
    return {}, 0
  end,
})

return chigui
