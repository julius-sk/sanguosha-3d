-- General: tj022__mouwenpin (谋文聘)  Skill: 镇卫
-- adapted from tenyear/pkg/tenyear_xinghuo/skills/zhenwei.lua (FreeKill community package, GPL-3.0)
-- 新增第三项：对使用者使用一张即时牌（基本牌或普通锦囊牌；用手牌，不计次数，距离照常）。

local zhenwei = fk.CreateSkill {
  name = "tj022__zhenwei",
}

Fk:loadTranslationTable{
  ["tj022__zhenwei"] = "镇卫",
  [":tj022__zhenwei"] = "当其他角色成为【杀】或黑色锦囊牌的唯一目标时，若其体力值不大于你，你可以弃置一张牌并选择一项：1.摸一张牌，然后将此牌转移给你；2.令此牌无效，回合结束后，使用者获得此牌。3.对使用者使用一张即时牌。",

  ["#tj022__zhenwei-invoke"] = "镇卫：%src 对 %dest 使用%arg，你可以弃置一张牌执行一项",
  ["#tj022__zhenwei-choice"] = "镇卫：%src 对 %dest 使用%arg，请选择一项",
  ["tj022__zhenwei_transfer"] = "摸一张牌，目标转移给你",
  ["tj022__zhenwei_recycle"] = "令此牌无效，回合结束后使用者获得之",
  ["tj022__zhenwei_use"] = "对使用者使用一张即时牌",
  ["#tj022__zhenwei-use"] = "镇卫：请对 %dest 使用一张即时牌",
}

---@param player ServerPlayer
---@param from ServerPlayer
local function usableIds(player, from)
  return table.filter(player:getHandlyIds(), function(id)
    local c = Fk:getCardById(id)
    return (c.type == Card.TypeBasic or (c.type == Card.TypeTrick and c.sub_type ~= Card.SubtypeDelayedTrick)) and
      player:canUseTo(c, from, { bypass_times = true })
  end)
end

zhenwei:addEffect(fk.TargetConfirming, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhenwei.name) and not player:isNude() and data.from ~= player and target ~= player and
      (data.card.trueName == "slash" or (data.card.type == Card.TypeTrick and data.card.color == Card.Black)) and
      data:isOnlyTarget(target) and not data.cancelled and target.hp <= player.hp
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = zhenwei.name,
      cancelable = true,
      prompt = "#tj022__zhenwei-invoke:" .. data.from.id .. ":" .. data.to.id .. ":" .. data.card:toLogString(),
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local skillName = zhenwei.name
    local room = player.room
    room:throwCard(event:getCostData(self).cards, skillName, player, player)
    if player.dead then return end
    local all_choices = { "tj022__zhenwei_transfer", "tj022__zhenwei_recycle", "tj022__zhenwei_use" }
    local choices = { "tj022__zhenwei_transfer", "tj022__zhenwei_recycle" }
    if not data.from.dead and #usableIds(player, data.from) > 0 then
      table.insert(choices, "tj022__zhenwei_use")
    end
    local choice = room:askToChoice(player, {
      choices = choices,
      all_choices = all_choices,
      skill_name = skillName,
      prompt = "#tj022__zhenwei-choice:" .. data.from.id .. ":" .. data.to.id .. ":" .. data.card:toLogString(),
    })
    if choice == "tj022__zhenwei_transfer" then
      player:drawCards(1, skillName)
      if not player.dead and not data.from:isProhibited(player, data.card) and
        data.card.skill:modTargetFilter(data.from, player, {}, data.card, { bypass_distances = true }) then
        if data:cancelCurrentTarget() then
          data:addTarget(player)
        end
      end
    elseif choice == "tj022__zhenwei_recycle" then
      data:cancelAllTarget()
      if not data.from.dead and room:getCardArea(data.card) == Card.Processing then
        data.from:addToPile(skillName, data.card, true, skillName)
      end
    else
      room:askToUseRealCard(player, {
        pattern = usableIds(player, data.from),
        skill_name = skillName,
        prompt = "#tj022__zhenwei-use::" .. data.from.id,
        cancelable = false,
        extra_data = {
          bypass_times = true,
          extraUse = true,
          exclusive_targets = { data.from.id },
        },
      })
    end
  end,
})

zhenwei:addEffect(fk.TurnEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return #player:getPile(zhenwei.name) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player.room:moveCardTo(player:getPile(zhenwei.name), Card.PlayerHand, player, fk.ReasonJustMove)
  end,
})

-- 只在敌人对友方用牌时发动，弃最便宜的一张牌；然后选“令此牌无效”
zhenwei:addAI(Fk.Ltk.AI.newDiscardStrategy {
  choose_cards = function(self, ai)
    if ai.data[4].skillName ~= self.skill_name then return nil end
    local parts = (ai.data[2] or ""):split(":")
    local from, to = ai.room:getPlayerById(tonumber(parts[2] or "")), ai.room:getPlayerById(tonumber(parts[3] or ""))
    if not (from and to and ai:isEnemy(from) and ai:isFriend(to)) then return {}, 0 end
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    if #cards == 0 or ai:getCardValue(cards[1], "keep_value") >= 80 then return {}, 0 end
    return { cards[1] }, 1
  end,
})
zhenwei:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    if table.contains(choices, "tj022__zhenwei_recycle") then return { "tj022__zhenwei_recycle" }, 1 end
    return { choices[1] }, 1
  end,
})

return zhenwei
