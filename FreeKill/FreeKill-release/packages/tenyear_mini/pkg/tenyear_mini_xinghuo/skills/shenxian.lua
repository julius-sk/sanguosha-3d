
local shenxian = fk.CreateSkill {
  name = "ty_m__shenxian",
}

Fk:loadTranslationTable{
  ["ty_m__shenxian"] = "甚贤",
  [":ty_m__shenxian"] = "每名角色的回合限一次，每当其他角色因弃置而失去基本牌后，你可以摸一张牌。",

  ["$ty_m__shenxian1"] = "愿尽己力，为君分忧。",
  ["$ty_m__shenxian2"] = "抚慰军心，以安国事。",
}

shenxian:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(shenxian.name) and
      player:usedSkillTimes(shenxian.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from and move.from ~= player and move.moveReason == fk.ReasonDiscard then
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

local AI = Fk.Ltk.AI
shenxian:addAI(AI.reuse("biyue", AI.InvokeStrategy))

return shenxian
