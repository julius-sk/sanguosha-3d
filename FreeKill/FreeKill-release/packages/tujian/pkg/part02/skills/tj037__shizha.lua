-- General: 谋程昱 (tj037__mouchengyu) / Skill: 识诈 (tj037__shizha)
-- adapted from tenyear/pkg/tenyear_mou/skills/shizha.lua (FreeKill community package, GPL-3.0)
local tj037__shizha = fk.CreateSkill {
  name = "tj037__shizha",
}

Fk:loadTranslationTable{
  ["tj037__shizha"] = "识诈",
  [":tj037__shizha"] = "每回合限一次，一名角色体力值变化后，你可以观看牌堆顶三张牌并选择其中一张牌获得并记录之直到本轮结束。一名角色使用记录的牌名时，你可以移去此记录令此牌无效。",

  ["@[private]$tj037__shizha-round"] = "识诈",
  ["#tj037__shizha-invoke"] = "识诈：是否令 %dest 使用的%arg无效？",

}

local U = require "packages.utility.utility"

---@param player ServerPlayer
local shizhaOnUse = function(_, _, _, player, _)
  local room = player.room
  local ids = room:getNCards(3)
  room:turnOverCardsFromDrawPile(player, ids, tj037__shizha.name, false)
  local id = room:askToChooseCard(player, {
    target = player,
    flag = {
      card_data = {
        { "tj037__shizha", ids }
      }
    },
    skill_name = tj037__shizha.name
  })
  local mark = U.getPrivateMark(player, "$tj037__shizha-round")
  if table.insertIfNeed(mark, Fk:getCardById(id).trueName) then
    U.setPrivateMark(player, "$tj037__shizha-round", mark)
  end
  room:obtainCard(player, id, false, fk.ReasonJustMove, player, tj037__shizha.name)
  table.removeOne(ids, id)
  room:returnCardsToDrawPile(player, ids, tj037__shizha.name, "top", false)
end

tj037__shizha:addEffect(fk.HpRecover, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj037__shizha.name) and player:usedSkillTimes(tj037__shizha.name) == 0
  end,
  on_use = shizhaOnUse,
})

tj037__shizha:addEffect(fk.HpChanged, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return data.num <= 0 and player:hasSkill(tj037__shizha.name) and player:usedSkillTimes(tj037__shizha.name) == 0
  end,
  on_use = shizhaOnUse,
})

tj037__shizha:addEffect(fk.CardUsing, {
  anim_type = "control",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj037__shizha.name) and table.contains(U.getPrivateMark(player, "$tj037__shizha-round"), data.card.trueName)
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local mark = U.getPrivateMark(player, "$tj037__shizha-round")
    table.removeOne(mark, data.card.trueName)
    if #mark > 0 then
      U.setPrivateMark(player, "$tj037__shizha-round", mark)
    else
      room:setPlayerMark(player, "@[private]$tj037__shizha-round", 0)
    end
    if room:askToSkillInvoke(player, {
      skill_name = tj037__shizha.name,
      prompt = "#tj037__shizha-invoke::"..target.id..":"..data.card:toLogString(),
    }) then
      data.nullifiedTargets = table.simpleClone(room.players)
    end
  end,
})

tj037__shizha:addLoseEffect(function(self, player, is_death)
  player.room:setPlayerMark(player, "@[private]$tj037__shizha-round", 0)
end)

-- AI：看牌拿牌总是要；记录的牌被敌人使用时令其无效（五谷/桃园这类对己方有益的不拦）。
tj037__shizha:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    local prompt = ai.data[2]
    if not (prompt and prompt:startsWith("#tj037__shizha-invoke")) then return true end
    local to = ai.room:getPlayerById(tonumber(prompt:split(":")[3]))
    local use = ai.room.logic:getCurrentEvent():findParent(GameEvent.UseCard, true)
    local card = use and use.data.card
    if card and table.contains({ "amazing_grace", "god_salvation" }, card.trueName) then return false end
    return to ~= nil and ai:isEnemy(to)
  end,
})

return tj037__shizha
