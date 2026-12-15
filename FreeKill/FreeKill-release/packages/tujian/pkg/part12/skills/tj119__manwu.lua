-- General: 沙摩柯 (tj119__shamoke) / Skill: 蛮武
-- original；「视为拥有武器特效」用锁定视为技的 skill_filter，写法参考 sxrm/pkg/greed/skills/yuzhu.lua 和
-- part03/skills/tj022__zhujiang.lua（FreeKill community package, GPL-3.0）
-- 判断（待用户确认）：
--   * 「武器特效」＝该武器牌的装备技能（不含攻击范围）；记录后本局一直有效，即使之后失去蛮武；
--   * 「叠加使用」：不同武器的特效可以同时生效；同一种武器的特效（比如同时装备着一把同名武器）引擎里只能算一次；
--   * 「失去装备区的武器牌」包括被替换、被弃置、被获得；可以废除的是武器栏以外任一可用的装备栏。
local manwu = fk.CreateSkill {
  name = "tj119__manwu",
}

Fk:loadTranslationTable{
  ["tj119__manwu"] = "蛮武",
  [":tj119__manwu"] = "当你失去装备区的武器牌时，你可以废除一个非武器栏，本局游戏视为拥有该武器的武器特效且【杀】的结算中你可叠加使用此武器特效。",

  ["#tj119__manwu-slot"] = "蛮武：你可以废除一个非武器栏，本局游戏视为拥有【%arg】的武器特效",
  ["@$tj119__manwu"] = "蛮武",
}

local SKILLS = "tj119__manwu_skills"

manwu:addEffect(fk.AfterCardsMove, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if not player:hasSkill(manwu.name) then return end
    if not table.find(player:getAvailableEquipSlots(), function(s) return s ~= Player.WeaponSlot end) then return end
    local ids = {}
    for _, move in ipairs(data) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip and Fk:getCardById(info.cardId).sub_type == Card.SubtypeWeapon then
            table.insert(ids, info.cardId)
          end
        end
      end
    end
    if #ids > 0 then
      event:setCostData(self, { ids = ids })
      return true
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local ids = event:getCostData(self).ids
    local slots = table.filter(player:getAvailableEquipSlots(), function(s) return s ~= Player.WeaponSlot end)
    local choice = room:askToChoice(player, {
      choices = slots,
      skill_name = manwu.name,
      prompt = "#tj119__manwu-slot:::" .. Fk:getCardById(ids[1]).name,
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { ids = ids, slot = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cost = event:getCostData(self)
    room:abortPlayerArea(player, cost.slot)
    for _, id in ipairs(cost.ids) do
      local card = Fk:getCardById(id)
      room:addTableMarkIfNeed(player, "@$tj119__manwu", id)
      local skills = card.getEquipSkills and card:getEquipSkills(player) or {}
      for _, s in ipairs(skills) do
        room:addTableMarkIfNeed(player, SKILLS, s.name)
      end
    end
  end,
})

-- 只看标记，不调用 hasSkill（hasSkill 会反过来询问所有 skill_filter）
manwu:addEffect("filter", {
  skill_filter = function(self, player)
    local list = player:getTableMark(SKILLS)
    if #list > 0 then return list end
  end,
})

-- AI：失去的武器带有尚未拥有的特效时，按 宝物栏 → 进攻马栏 → 防御马栏 的顺序废除一个空着的栏；
-- 不废防具栏、不废有牌的栏，没有合适的就不发动。
manwu:addAI(Fk.Ltk.AI.newChoicesStrategy {
  think = function(self, ai)
    local choices = ai.data[1]
    local player = ai.player
    local e = ai.room.logic:getCurrentEvent()
    local ids = {}
    local me = e and e:findParent(GameEvent.MoveCards, true)
    for _, move in ipairs(me and me.data or {}) do
      if move.from == player then
        for _, info in ipairs(move.moveInfo) do
          if info.fromArea == Card.PlayerEquip and Fk:getCardById(info.cardId).sub_type == Card.SubtypeWeapon then
            table.insert(ids, info.cardId)
          end
        end
      end
    end
    local owned = player:getTableMark(SKILLS)
    local new = #ids == 0 or table.find(ids, function(id)
      local card = Fk:getCardById(id)
      local skills = card.getEquipSkills and card:getEquipSkills(player) or {}
      return table.find(skills, function(s) return not table.contains(owned, s.name) end) ~= nil
    end)
    if new then
      local subtype = { TreasureSlot = Card.SubtypeTreasure, OffensiveRideSlot = Card.SubtypeOffensiveRide,
        DefensiveRideSlot = Card.SubtypeDefensiveRide }
      for _, slot in ipairs({ "TreasureSlot", "OffensiveRideSlot", "DefensiveRideSlot" }) do
        if table.contains(choices, slot) and player:hasEmptyEquipSlot(subtype[slot]) then
          return { slot }, 1
        end
      end
    end
    return { "Cancel" }, 0
  end,
})

return manwu
