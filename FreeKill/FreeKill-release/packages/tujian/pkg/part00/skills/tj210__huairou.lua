-- General: 陆抗 (tj210__lukang)
-- Skill: 怀柔 (tj210__huairou)
-- adapted from shzl/pkg/thunder/skills/huairou.lua (GPL-3.0)
local huairou = fk.CreateSkill {
  name = "tj210__huairou",
}

Fk:loadTranslationTable{
  ["tj210__huairou"] = "怀柔",
  [":tj210__huairou"] = "出牌阶段，你可以重铸已废除装备栏对于的装备牌，并指定获得一张基本牌或者锦囊牌（每个牌名每回合限一次）。",

  ["#tj210__huairou"] = "怀柔：重铸一张已废除装备栏对应的装备牌，并指定一个基本牌或锦囊牌的牌名（重铸后从牌堆或弃牌堆获得一张该牌名的牌）",
}

huairou:addEffect("active", {
  anim_type = "drawcard",
  prompt = "#tj210__huairou",
  card_num = 1,
  target_num = 0,
  can_use = function(self, player)
    return #player.sealedSlots > 0
  end,
  interaction = function(self, player)
    local all_names = Fk:getAllCardNames("btd")
    local names = table.filter(all_names, function (name)
      return not table.contains(player:getTableMark("tj210__huairou-turn"), name)
    end)
    if #names == 0 then return end
    return UI.CardNameBox { choices = names, all_choices = all_names }
  end,
  card_filter = function(self, player, to_select, selected)
    if #selected > 0 or self.interaction.data == nil then return false end
    local card = Fk:getCardById(to_select)
    return card.type == Card.TypeEquip and
      table.contains(player.sealedSlots, Util.convertSubtypeAndEquipSlot(card.sub_type))
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local name = self.interaction.data
    if type(name) ~= "string" then return end
    room:addTableMark(player, "tj210__huairou-turn", name)
    -- 用户 2026-12-11 裁定：正常重铸，然后从牌堆或弃牌堆获得一张指定牌名的牌
    room:recastCard(effect.cards, player, huairou.name)
    if player.dead then return end
    local ids = room:getCardsFromPileByRule(name, 1, "allPiles")
    if #ids > 0 then
      room:obtainCard(player, ids, true, fk.ReasonJustMove, player, huairou.name)
    end
  end,
})

-- AI：手里有装不上的装备（对应栏已废除）就重铸，指定牌名按顺序挑本回合还能选的：
-- 受伤时【桃】，然后【无中生有】【顺手牵羊】【过河拆桥】【杀】【闪】。
local huairou_wants = { "ex_nihilo", "snatch", "dismantlement", "slash", "jink" }
huairou:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 8,
  think = function(self, ai)
    local skill = Fk.skills[self.skill_name]
    local spec = skill.interaction and skill:interaction(ai.player)
    if not spec then return end
    local wants = table.simpleClone(huairou_wants)
    if ai.player:isWounded() then table.insert(wants, 1, "peach") end
    local name = table.find(wants, function(n) return table.contains(spec.choices or {}, n) end)
    if not name then return end
    ai.handler:update("Interaction", "1", "update", name)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return end
    return { { cards[1] }, {}, name }, 80
  end,
})

return huairou
