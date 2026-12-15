-- General: 谋程普 (tj216__mouchengpu) / Skill: 疠火
-- adapted from tenyear/pkg/tenyear_ex/skills/lihuo.lua (GPL-3.0)
-- 判断：「非火【杀】」包括普通、雷、冰、毒等其他【杀】；改成火【杀】后不再有官方那条「造成伤害后失去体力」。
local lihuo = fk.CreateSkill {
  name = "tj216__lihuo",
}

Fk:loadTranslationTable{
  ["tj216__lihuo"] = "疠火",
  [":tj216__lihuo"] = "你使用的非火【杀】可以改为火【杀】，你使用火【杀】可以多选择一个目标。你的火【杀】造成伤害时你可以失去一点体力或翻面令此伤害+1。",

  ["#tj216__lihuo-change"] = "疠火：是否将%arg改为火【杀】？",
  ["#tj216__lihuo-choose"] = "疠火：你可以为此%arg增加一个目标",
  ["#tj216__lihuo-dmg"] = "疠火：你可以失去1点体力或翻面，令对 %dest 的伤害+1",
  ["tj216__lihuo_losehp"] = "失去1点体力",
  ["tj216__lihuo_turnover"] = "翻面",
}

lihuo:addEffect(fk.AfterCardUseDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lihuo.name) and data.card.trueName == "slash" and
      data.card.name ~= "fire__slash"
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = lihuo.name,
      prompt = "#tj216__lihuo-change:::" .. data.card:toLogString(),
    })
  end,
  on_use = function(self, event, target, player, data)
    data:changeCard("fire__slash")
  end,
})

lihuo:addEffect(fk.AfterCardTargetDeclared, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lihuo.name) and data.card.name == "fire__slash" and
      #data:getExtraTargets() > 0
  end,
  on_cost = function(self, event, target, player, data)
    local tos = player.room:askToChoosePlayers(player, {
      targets = data:getExtraTargets(),
      min_num = 1,
      max_num = 1,
      prompt = "#tj216__lihuo-choose:::" .. data.card:toLogString(),
      skill_name = lihuo.name,
      cancelable = true,
    })
    if #tos > 0 then
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local to = event:getCostData(self).tos[1]
    player.room:sendLog{ type = "#AddTargetsBySkill", from = player.id, to = { to.id }, arg = lihuo.name,
      arg2 = data.card:toLogString() }
    data:addTarget(to)
  end,
})

lihuo:addEffect(fk.DamageCaused, {
  anim_type = "offensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(lihuo.name) and data.card and data.card.name == "fire__slash"
  end,
  on_cost = function(self, event, target, player, data)
    local choice = player.room:askToChoice(player, {
      choices = { "tj216__lihuo_losehp", "tj216__lihuo_turnover", "Cancel" },
      skill_name = lihuo.name,
      prompt = "#tj216__lihuo-dmg::" .. data.to.id,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice, tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    if event:getCostData(self).choice == "tj216__lihuo_losehp" then
      player.room:loseHp(player, 1, lihuo.name)
    else
      player:turnOver()
    end
    data:changeDamage(1)
  end,
})

-- AI：总是改火杀、加敌人为目标；加伤只对敌人：背面朝上时翻面（等于翻回正面），否则体力≥3才失去体力
lihuo:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
lihuo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local to = table.find(ai:getEnabledTargets(), function(p) return ai:isEnemy(p) end)
    return to and { to } or {}, 1
  end,
})
lihuo:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local parts = (ai.data[6] or ""):split(":")
    local to = parts[3] and ai.room:getPlayerById(tonumber(parts[3]))
    if to and ai:isEnemy(to) then
      if not ai.player.faceup then return { "tj216__lihuo_turnover" }, 1 end
      if ai.player.hp >= 3 then return { "tj216__lihuo_losehp" }, 1 end
    end
    return { "Cancel" }, 0
  end,
})

return lihuo
