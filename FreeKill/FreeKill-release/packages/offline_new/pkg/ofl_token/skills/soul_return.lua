
local skill = fk.CreateSkill {
  name = "soul_return_skill",
}

skill:addEffect("cardskill", {
  prompt = "#soul_return_skill",
  target_num = 1,
  mod_target_filter = Util.TrueFunc,
  target_filter = Util.CardTargetFilter,
  on_action = function(self, room, use, finished)
    if finished and room:getCardArea(use.card) == Card.Processing and not use.card:isVirtual() then
      room:setCardMark(use.card, MarkEnum.DestructIntoDiscard, 1)
    end
  end,
  on_effect = function(self, room, effect)
    local target = effect.to
    if target:getMark("wanghunm") ~= 0 then
      room:handleAddLoseSkills(target, target:getMark("wanghunm"))
      room:setPlayerMark(target, "wanghunm", 0)
    end
  end,
})

return skill
