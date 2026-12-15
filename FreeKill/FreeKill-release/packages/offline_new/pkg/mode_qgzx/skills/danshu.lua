
local danshu = fk.CreateSkill {
  name = "danshu",
}

Fk:loadTranslationTable{
  ["danshu"] = "丹书",
  [":danshu"] = "当你于回合外失去牌后，你可以判定，若为红色，你回复1点体力。",

  ["#danshu-invoke"] = "丹书：你可以判定，若为红色，你回复1点体力",
}

danshu:addEffect(fk.AfterCardsMove, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(danshu.name) and player.room:getCurrent() ~= player then
      for _, move in ipairs(data) do
        if move.from == player then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea == Card.PlayerHand or info.fromArea == Card.PlayerEquip then
              return true
            end
          end
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = danshu.name,
      prompt = "#danshu-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local judge = {
      who = player,
      reason = danshu.name,
      pattern = ".|.|red",
    }
    room:judge(judge)
    if judge:matchPattern() and not player.dead then
      room:recover{
        who = player,
        num = 1,
        recoverBy = player,
        skillName = danshu.name,
      }
    end
  end,
})

danshu:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = function(self, ai)
    return ai:getBenefitOfEvents(function(logic)
      logic:judge({
        who = ai.player,
        reason = self.skill_name,
        pattern = ".|.|red",
      })
      logic:recover {
        who = ai.player,
        num = 1,
        recoverBy = ai.player,
        skillName = danshu.name,
      }
    end) >= 0
  end,
})

return danshu
