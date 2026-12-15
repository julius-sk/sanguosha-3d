-- General: tj022__mouwenpin (谋文聘)  Skill: 驻江
-- 原创技能。任意牌置入防具栏用 pkg/cards 的空白防具 armor__tj_blank（做法同 part02/skills/tj235__rongjia.lua）；
-- 「视为装备」用锁定视为技（filter skill）的 skill_filter，写法参考 sxrm/pkg/greed/skills/yuzhu.lua (FreeKill community package, GPL-3.0)

local zhujiang = fk.CreateSkill {
  name = "tj022__zhujiang",
}

Fk:loadTranslationTable{
  ["tj022__zhujiang"] = "驻江",
  [":tj022__zhujiang"] = "每个回合开始时，若你的防具区没有牌，你可以将一张牌置于你的防具区（每种花色每轮限一次）。你的防具区里有牌时，你视为同时装备以下防具中的前X张：八卦阵、仁王盾、黑光铠、白银狮子、护心镜。当你失去防具区的牌时，你摸X张牌（X为你已损失的体力值+1）。",

  ["#tj022__zhujiang-put"] = "驻江：你可以将一张牌置于你的防具区（本轮已用过的花色不能再用）",
  ["#tj022__zhujiang-mirror"] = "驻江（护心镜）：是否将防具区的牌置入弃牌堆，防止此伤害？",
  ["@tj022__zhujiang-round"] = "驻江",
}

-- 前四件直接借用原装备技能；护心镜是一次性的（用后置入弃牌堆），由本技能自己实现（见下）
local ARMORS = { "#eight_diagram_skill", "#nioh_shield_skill", "#dark_armor_skill", "#silver_lion_skill" }

---@param player Player
local function X(player)
  return player:getLostHp() + 1
end

---@param player Player
local function armorIds(player)
  return player:getEquipments(Card.SubtypeArmor)
end

zhujiang:addEffect(fk.TurnStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(zhujiang.name) and #armorIds(player) == 0 and
      player:hasEmptyEquipSlot(Card.SubtypeArmor) and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local used = player:getTableMark("@tj022__zhujiang-round")
    local ids = table.filter(player:getCardIds("he"), function(id)
      return not table.contains(used, Fk:getCardById(id):getSuitString(true))
    end)
    if #ids == 0 then return false end
    local cards = player.room:askToCards(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = zhujiang.name,
      pattern = tostring(Exppattern{ id = ids }),
      prompt = "#tj022__zhujiang-put",
      cancelable = true,
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local id = event:getCostData(self).cards[1]
    room:addTableMark(player, "@tj022__zhujiang-round", Fk:getCardById(id):getSuitString(true))
    -- 一律包成空白防具置入（即使它本身是装备牌：牌面是「置于」而不是「使用」，不带它自己的装备效果）
    local card = Fk:cloneCard("armor__tj_blank")
    card:addSubcard(id)
    room:moveCardIntoEquip(player, card, zhujiang.name, true, player)
  end,
})

-- hasSkill 会反过来询问所有 skill_filter，这里用一个标志防止无限递归（re-entrancy guard）
local in_filter = false
zhujiang:addEffect("filter", {
  skill_filter = function(self, player)
    if in_filter then return end
    in_filter = true
    local has = player:hasSkill(zhujiang.name)
    in_filter = false
    if has and #armorIds(player) > 0 then
      local ret = {}
      for i = 1, math.min(X(player), #ARMORS) do
        if Fk.skills[ARMORS[i]] then
          table.insert(ret, ARMORS[i])
        end
      end
      return ret
    end
  end,
})

-- 第五件：护心镜。原牌效果是「将护心镜置入弃牌堆，防止此伤害」；这里没有真的护心镜，
-- 改为把防具区的牌置入弃牌堆（随后照常触发下面的摸牌）。防具被无视时（青釭剑等）不生效。
zhujiang:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(zhujiang.name) and #armorIds(player) > 0 and X(player) >= 5 and
      (data.damage > 1 or data.damage >= (player.hp + player.shield)) then
      -- 借来的八卦阵此时是否生效 = 防具是否被无视
      return player:hasSkill("#eight_diagram_skill")
    end
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = zhujiang.name,
      prompt = "#tj022__zhujiang-mirror",
    })
  end,
  on_use = function(self, event, target, player, data)
    data:preventDamage()
    player.room:moveCards{
      ids = armorIds(player),
      from = player,
      toArea = Card.DiscardPile,
      moveReason = fk.ReasonPutIntoDiscardPile,
      skillName = zhujiang.name,
    }
  end,
})

zhujiang:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(zhujiang.name) then return end
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip and info.beforeCard and info.beforeCard.sub_type == Card.SubtypeArmor then
            return true
          end
        end
      end
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    player:drawCards(X(player), zhujiang.name)
  end,
})

-- skill_filter 只让 hasSkill 返回 true；借来的装备技能若本局从没有人真的装备过，
-- 它的触发效果（trigger effect）就没登记进事件表，不会被询问。获得本技能时手动登记一次（重复登记会被引擎忽略）。
zhujiang:addAcquireEffect(function(self, player, is_start)
  local room = player.room
  for _, name in ipairs(ARMORS) do
    local s = Fk.skills[name]
    if s then
      local list = { table.unpack(s.related_skills) }
      table.insert(list, s)
      for _, e in ipairs(list) do
        if e:isInstanceOf(TriggerSkill) then
          room.logic:addTriggerSkill(e)
        elseif e:isInstanceOf(StatusSkill) then
          room.status_skills[e.class] = room.status_skills[e.class] or {}
          table.insertIfNeed(room.status_skills[e.class], e)
        end
      end
    end
  end
end)

-- 防具区空着就放最便宜的一张（手牌优先，不动已装备的牌）；护心镜总是用
zhujiang:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = table.filter(ai:getEnabledCards(), function(id) return table.contains(ai.player:getCardIds("h"), id) end)
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})
zhujiang:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return zhujiang
