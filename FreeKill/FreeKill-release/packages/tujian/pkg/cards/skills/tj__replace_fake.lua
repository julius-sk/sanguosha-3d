-- 偷梁换柱（用户版本，文字见网站 cards.json；与用间篇原版不同）：出牌阶段，对一名装备区牌数大于你的角色使用。
-- 其将装备区里的X张牌置入你的装备区（X为你与其装备区牌数之差的一半，向上取整）。
-- 由目标选牌；你对应的装备栏已有牌时，那张牌不能选（不替换）。
local skill = fk.CreateSkill {
  name = "tj__replace_fake_skill",
}

Fk:loadTranslationTable{
  ["#tj__replace_fake-give"] = "偷梁换柱：将装备区里的%arg张牌置入 %src 的装备区",
}

local function movable(from, to)
  return table.filter(to:getCardIds("e"), function(id)
    return from:hasEmptyEquipSlot(Fk:getCardById(id).sub_type)
  end)
end

skill:addEffect("cardskill", {
  prompt = "#tj__replace_fake_skill",
  target_num = 1,
  mod_target_filter = function(self, player, to_select, selected, card, extra_data)
    return to_select ~= player and #to_select:getCardIds("e") > #player:getCardIds("e")
  end,
  target_filter = Util.CardTargetFilter,
  on_effect = function(self, room, effect)
    local from, to = effect.from, effect.to
    if from.dead or to.dead then return end
    local diff = #to:getCardIds("e") - #from:getCardIds("e")
    if diff <= 0 then return end
    local x = (diff + 1) // 2
    for _ = 1, x do
      if from.dead or to.dead then break end
      local ids = movable(from, to)
      if #ids == 0 then break end
      local chosen = ids
      if #ids > 1 then
        chosen = room:askToCards(to, {
          min_num = 1, max_num = 1, include_equip = true,
          pattern = tostring(Exppattern{ id = ids }),
          skill_name = skill.name,
          prompt = "#tj__replace_fake-give:" .. from.id .. "::1",
          cancelable = false,
        })
        if #chosen == 0 then chosen = { ids[1] } end
      end
      room:moveCardIntoEquip(from, chosen[1], skill.name, false, to)
    end
  end,
})

return skill
