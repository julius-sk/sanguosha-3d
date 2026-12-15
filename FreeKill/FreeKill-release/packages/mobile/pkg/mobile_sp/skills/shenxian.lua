
local shenxian = fk.CreateSkill {
  name = "mobile__shenxian",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["mobile__shenxian"] = "甚贤",
  [":mobile__shenxian"] = "锁定技，有角色的基本牌因弃置进入弃牌堆后，你摸一张牌。",

  ["$mobile__shenxian1"] = "非为沙场之将，愿尽复国之心！",
  ["$mobile__shenxian2"] = "辅君复汉，臣妾当效己力！",
}

shenxian:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shenxian.name) then
      for _, move in ipairs(data) do
        if move.moveReason == fk.ReasonDiscard and move.from then
          for _, info in ipairs(move.moveInfo) do
            if (info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip) and
              info.beforeCard.type == Card.TypeBasic then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    player:drawCards(1, shenxian.name)
  end,
})

return shenxian
