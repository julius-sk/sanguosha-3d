
local yongqie = fk.CreateSkill {
  name = "ofl_evil__yongqie",
}

Fk:loadTranslationTable{
  ["ofl_evil__yongqie"] = "勇怯",
  [":ofl_evil__yongqie"] = "当你受到伤害后，你可以摸一张牌，伤害来源弃置一张手牌。",
}

yongqie:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, yongqie.name)
    if data.from and not data.from.dead and not data.from:isKongcheng() then
      room:askToDiscard(data.from, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = yongqie.name,
        cancelable = false,
      })
    end
  end,
})

local AI = Fk.Ltk.AI
yongqie:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return yongqie
