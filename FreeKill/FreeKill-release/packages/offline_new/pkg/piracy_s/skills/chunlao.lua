
local chunlao = fk.CreateSkill {
  name = "ofl_evil__chunlao",
  derived_piles = "chengpu_chun",
}

Fk:loadTranslationTable{
  ["ofl_evil__chunlao"] = "醇醪",
  [":ofl_evil__chunlao"] = "回合结束时，若你没有“醇”，你可以将任意张【杀】置于武将牌上，称为“醇”；"..
  "一名角色进入濒死状态时，你可以移去一张“醇”，其视为使用一张【酒】。",
}

chunlao:addEffect(fk.TurnEnd, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chunlao.name) and
      #player:getPile("chengpu_chun") == 0 and not player:isKongcheng()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      skill_name = chunlao.name,
      min_num = 1,
      max_num = player:getHandcardNum(),
      pattern = "slash",
      prompt = "#chunlao-ask",
    })
    if #cards > 0 then
      event:setCostData(self, { cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    player:addToPile("chengpu_chun", event:getCostData(self).cards, true, chunlao.name)
  end,
})

chunlao:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(chunlao.name) and #player:getPile("chengpu_chun") > 0 and
      target.dying and target:canUseTo(Fk:cloneCard("analeptic", nil, nil, chunlao.name), target)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local cards = room:askToCards(player, {
      skill_name = chunlao.name,
      min_num = 1,
      max_num = 1,
      pattern = ".|.|.|chengpu_chun",
      prompt = "#chunlao-invoke::"..target.id,
      expand_pile = "chengpu_chun",
    })
    if #cards > 0 then
      event:setCostData(self, { tos = { target }, cards = cards })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local cards = event:getCostData(self).cards
    room:moveCardTo(cards, Card.DiscardPile, nil, fk.ReasonPutIntoDiscardPile, chunlao.name, nil, true, player)
    if not target.dead then
      local analeptic = Fk:cloneCard("analeptic", nil, nil, chunlao.name)
      analeptic.skillName = chunlao.name
      if target:canUseTo(analeptic, target) then
        room:useCard({
          from = target,
          tos = { target },
          card = analeptic,
          extra_data = {
            analepticRecover = true,
          },
        })
      end
    end
  end,
})

return chunlao
