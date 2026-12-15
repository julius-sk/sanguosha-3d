-- General: 曹冲 (tj029__caochong) / Skill: 传术 (tj029__chuanshu)
-- 图鉴原创（官方两版「传术」都与此无关）
local chuanshu = fk.CreateSkill {
  name = "tj029__chuanshu",
}

Fk:loadTranslationTable{
  ["tj029__chuanshu"] = "传术",
  [":tj029__chuanshu"] = "当你使用【杀】指定唯一目标后或成为【杀】的唯一目标后，使用者每满足一项便可以弃置目标角色的一张牌：1.装备了武器牌；2.此【杀】受【酒】效果影响。",

  ["#tj029__chuanshu-discard"] = "传术：你可以弃置 %dest 至多%arg张牌",
}

local function count(data)
  local n = 0
  if #data.from:getEquipments(Card.SubtypeWeapon) > 0 then n = n + 1 end
  local use = data.use
  if use and use.extra_data and (use.extra_data.drankBuff or 0) > 0 then n = n + 1 end
  return n
end

local spec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chuanshu.name) and data.card.trueName == "slash" and
      data.from and not data.from.dead and not data.to.dead and data.from ~= data.to and
      data:isOnlyTarget(data.to) and not data.to:isNude() and count(data) > 0
  end,
  -- 弃牌的是【杀】的使用者（可能不是曹冲本人）
  on_cost = function(self, event, target, player, data)
    local n = math.min(count(data), #data.to:getCardIds("he"))
    local cards = player.room:askToChooseCards(data.from, {
      target = data.to, min = 0, max = n, flag = "he",
      skill_name = chuanshu.name,
      prompt = "#tj029__chuanshu-discard::" .. data.to.id .. ":" .. n,
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards, tos = { data.to } })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player.room:throwCard(event:getCostData(self).cards, chuanshu.name, data.to, data.from)
  end,
}
chuanshu:addEffect(fk.TargetSpecified, spec)
chuanshu:addEffect(fk.TargetConfirmed, spec)

-- AI：弃牌的是【杀】的使用者。目标是敌人就弃满：先弃装备（防具/坐骑影响大），再弃看得见的值钱手牌，
-- 最后是看不见的手牌（id 已打乱，等于随机）；目标不是敌人就不弃（返回 {} = 取消）。
chuanshu:addAI(Fk.Ltk.AI.newChooseCardsStrategy {
  choose_cards = function(self, ai)
    local ex = ai.data.extra_data or {}
    local to = ex.to and ai.room:getPlayerById(ex.to)
    if not (to and ai:isEnemy(to)) then return {}, 0 end
    local equips, known, hidden = {}, {}, {}
    for _, pile in ipairs(ai.data.data or {}) do
      for _, id in ipairs(pile[2]) do
        if ex.visible_data and ex.visible_data[tostring(id)] == false then
          table.insert(hidden, id)
        elseif ai.room:getCardArea(id) == Card.PlayerEquip then
          table.insert(equips, id)
        else
          table.insert(known, id)
        end
      end
    end
    ai:sortCards(known, "keep_value", true)
    local res = {}
    for _, list in ipairs({ equips, known, hidden }) do
      for _, id in ipairs(list) do
        if #res >= (ex.max or 1) then break end
        table.insert(res, id)
      end
    end
    return res, 30 * #res
  end,
})

return chuanshu
