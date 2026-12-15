-- 朱佩兰 (tj260__zhupeilan) / 辞虑 (tj260__cilv)
-- adapted from tenyear/pkg/tenyear_huicui/skills/cilv.lua (FreeKill community package, GPL-3.0)

local tj260__cilv = fk.CreateSkill {
  name = "tj260__cilv",
  dynamic_desc = function (self, player)
    if #player:getTableMark(self.name) == 3 then
      return "dummyskill"
    elseif player:getMark(self.name) ~= 0 then
      local str = {}
      for i = 1, 3, 1 do
        if table.contains(player:getMark(self.name), i) then
          table.insert(str, "<s>"..Fk:translate("tj260__cilv"..i).."</s>")
        else
          table.insert(str, Fk:translate("tj260__cilv"..i))
        end
      end
      return "tj260__cilv_inner:"..table.concat(str, "；")
    end
  end,
}

Fk:loadTranslationTable{
  ["tj260__cilv"] = "辞虑",
  [":tj260__cilv"] = "当你成为即时牌的目标后，你可以摸X张牌（X为此技能的剩余选项数），然后若你的手牌数大于体力上限，你选择一项并移除该选项：1.此牌对你无效；2.防止此牌造成的伤害；3.此牌结算结束后获得之。",

  [":tj260__cilv_inner"] = "当你成为即时牌的目标后，你可以摸X张牌（X为此技能的剩余选项数），然后若你的手牌数大于体力上限，你选择一项并移除该选项：{1}。",

  ["#tj260__cilv-choose"] = "辞虑：选择一项对%arg执行",
  ["tj260__cilv1"] = "此牌对你无效",
  ["tj260__cilv2"] = "防止此牌造成伤害",
  ["tj260__cilv3"] = "此牌结算后你获得之",

}

tj260__cilv:addEffect(fk.TargetConfirmed, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj260__cilv.name) and
      (data.card.type == Card.TypeBasic or data.card:isCommonTrick()) and #player:getTableMark(tj260__cilv.name) < 3
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3 - #player:getTableMark(tj260__cilv.name), tj260__cilv.name)
    if player.dead or player:getHandcardNum() <= player.maxHp then return end

    local all_choices = {"tj260__cilv1", "tj260__cilv2", "tj260__cilv3"}
    local choices = table.filter({1, 2, 3}, function (i)
      return not table.contains(player:getTableMark(tj260__cilv.name), i)
    end)
    if #choices == 0 then return end
    choices = table.map(choices, function (i)
      return "tj260__cilv"..i
    end)
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = tj260__cilv.name,
      prompt = "#tj260__cilv-choose:::" .. data.card:toLogString(),
      all_choices = all_choices,
    })
    if player:hasSkill(tj260__cilv.name, true) then
      room:addTableMark(player, tj260__cilv.name, table.indexOf(all_choices, choice))
    end
    if choice == "tj260__cilv1" then
      data:setNullified(player)
    elseif choice == "tj260__cilv2" then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj260__cilv_defensive = player.id
    elseif choice == "tj260__cilv3" then
      data.extra_data = data.extra_data or {}
      data.extra_data.tj260__cilv_prey = data.extra_data.tj260__cilv_prey or {}
      table.insert(data.extra_data.tj260__cilv_prey, player.id)
    end
  end,
})

tj260__cilv:addLoseEffect(function (self, player, is_death)
  player.room:setPlayerMark(player, tj260__cilv.name, 0)
end)

tj260__cilv:addEffect(fk.CardUseFinished, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return not player.dead and
      data.extra_data and data.extra_data.tj260__cilv_prey and table.contains(data.extra_data.tj260__cilv_prey, player.id) and
      player.room:getCardArea(data.card) == Card.Processing
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, data.card, true, fk.ReasonJustMove, player, tj260__cilv.name)
  end,
})

tj260__cilv:addEffect(fk.DetermineDamageCaused, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if data.card then
      local use_event = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
      if not use_event then return false end
      local use = use_event.data
      return use.extra_data and use.extra_data.tj260__cilv_defensive == player.id
    end
  end,
  on_use = function (self, event, target, player, data)
    data:preventDamage()
  end,
})

-- AI：选项一共三个、用完技能就废，所以只在两种情况发动：
--   摸完手牌仍不超过体力上限（白摸，不耗选项）；或此牌是非友方的有害牌（伤害牌、顺手/过河）。
--   选项：伤害牌优先“防止伤害”，其他有害牌优先“无效”，无害的牌优先“结算后获得之”。
local function cilvUse(ai)
  local e = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
  return e and e.data
end
local function cilvHarmful(ai, use)
  if not (use and use.card) or (use.from and ai:isFriend(use.from)) then return false end
  return use.card.is_damage_card or table.contains({ "snatch", "dismantlement" }, use.card.trueName)
end

tj260__cilv:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local player = ai.player
    local x = 3 - #player:getTableMark(tj260__cilv.name)
    if player:getHandcardNum() + x <= player.maxHp then return true end
    return cilvHarmful(ai, cilvUse(ai))
  end,
})
tj260__cilv:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local use = cilvUse(ai)
    local order = { "tj260__cilv3", "tj260__cilv2", "tj260__cilv1" }
    if cilvHarmful(ai, use) then
      if use.card.is_damage_card then
        order = { "tj260__cilv2", "tj260__cilv1", "tj260__cilv3" }
      else
        order = { "tj260__cilv1", "tj260__cilv3", "tj260__cilv2" }
      end
    end
    for _, c in ipairs(order) do
      if table.contains(choices, c) then return { c }, 1 end
    end
    return { choices[1] }, 1
  end,
})

return tj260__cilv
