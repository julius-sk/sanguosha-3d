
local qingdao = fk.CreateSkill {
  name = "ofl_shi__qingdao",
}

Fk:loadTranslationTable{
  ["ofl_shi__qingdao"] = "清蹈",
  [":ofl_shi__qingdao"] = "当你受到伤害后，你可以从弃牌堆中获得一张【闪】并弃置一名角色一张牌；" ..
  "或你可以从弃牌堆中获得一张【杀】并使用一张手牌。",

  ["#ofl_shi__qingdao-invoke"] = "清蹈：你可以选择一项执行",
  ["ofl_shi__qingdao_jink"] = "获得一张【闪】，弃置一名角色一张牌",
  ["ofl_shi__qingdao_slash"] = "获得一张【杀】，使用一张手牌",
  ["#ofl_shi__qingdao-discard"] = "清蹈：弃置一名角色一张牌",
  ["#ofl_shi__qingdao-use"] = "清蹈：你可以使用一张手牌",

  ["$ofl_shi__qingdao1"] = "君子诚之为贵，自当据实以报。",
  ["$ofl_shi__qingdao2"] = "渊为一国之臣，诸事当为国计。",
}

qingdao:addEffect(fk.Damaged, {
  anim_type = "masochism",
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local choice = room:askToChoice(player, {
      choices = { "ofl_shi__qingdao_jink", "ofl_shi__qingdao_slash" },
      skill_name = qingdao.name,
      prompt = "#ofl_shi__qingdao-invoke",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      event:setCostData(self, { choice = choice })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local choice = event:getCostData(self).choice
    if choice == "ofl_shi__qingdao_jink" then
      local card = room:getCardsFromPileByRule("jink", 1, "discardPile")
      if #card > 0 then
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, qingdao.name, nil, true, player)
        if player.dead then return end
      end
      local targets = table.filter(room:getAlivePlayers(false), function(p)
        return not p:isNude()
      end)
      if #targets > 0 then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = targets,
          skill_name = qingdao.name,
          prompt = "#ofl_shi__qingdao-discard",
          cancelable = false,
        })[1]
        if to == player then
          room:askToDiscard(player, {
            min_num = 1,
            max_num = 1,
            include_equip = true,
            skill_name = qingdao.name,
            prompt = "#qingdao-discard::" .. player.id,
            cancelable = false,
          })
        else
          local id = room:askToChooseCard(player, {
            target = to,
            flag = "he",
            skill_name = qingdao.name,
            prompt = "#qingdao-discard::" .. to.id,
          })
          room:throwCard(id, qingdao.name, to, player)
        end
      end
    else
      local card = room:getCardsFromPileByRule("slash", 1, "discardPile")
      if #card > 0 then
        room:moveCardTo(card, Card.PlayerHand, player, fk.ReasonJustMove, qingdao.name, nil, true, player)
        if player.dead then return end
      end
      room:askToUseRealCard(player, {
        skill_name = qingdao.name,
        pattern = ".|.|.|hand",
        prompt = "#ofl_shi__qingdao-use",
        extra_data = {
          bypass_times = true,
          extraUse = true,
        },
      })
    end
  end,
})

return qingdao
