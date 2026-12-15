local yexin = fk.CreateSkill {
  name = "yexin",
  derived_piles = "zhonghui_heart",
}

Fk:loadTranslationTable{
  ["yexin"] = "野心",
  [":yexin"] = "当你造成或受到伤害后，你可以摸一张牌，然后将一张手牌置于武将牌上，称为“心”；每有一张“心”，你的手牌上限+1。",

  ["zhonghui_heart"] = "权",
  ["#yexin-ask"] = "野心：将一张手牌置为“心”",
}

local spec = {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, yexin.name)
    if player:isKongcheng() or not player:hasSkill(yexin.name, true) then return end
    local card = room:askToCards(player, {
      skill_name = yexin.name,
      include_equip = false,
      min_num = 1,
      max_num = 1,
      prompt = "#yexin-ask",
      cancelable = false,
    })
    player:addToPile("zhonghui_heart", card, true, yexin.name)
  end,
}
yexin:addEffect(fk.Damage, spec)
yexin:addEffect(fk.Damaged, spec)

yexin:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(yexin.name) then
      return #player:getPile("zhonghui_heart")
    end
  end,
})

return yexin
