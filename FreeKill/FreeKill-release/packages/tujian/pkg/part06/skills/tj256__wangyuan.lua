-- General: tj256__ruiji (芮姬)  Skill: tj256__wangyuan (妄缘)
-- adapted from tenyear/tenyear_huicui/skills/wangyuan.lua
local wangyuan = fk.CreateSkill {
  name = "tj256__wangyuan",
  derived_piles = "tj256__wang",
}

Fk:loadTranslationTable{
  ["tj256__wangyuan"] = "妄缘",
  [":tj256__wangyuan"] = "当你于回合外失去牌后，你可以随机将牌堆中一张基本牌或锦囊牌置于你的武将牌上，称为“妄”（每种牌名的牌限一张，总数至多为游戏人数）。",

  ["tj256__wang"] = "妄",
  ["#tj256__wangyuan-invoke"] = "妄缘：是否增加一张“妄”？",

}

wangyuan:addEffect(fk.AfterCardsMove, {
  anim_type = "special",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(wangyuan.name) and player.room.current ~= player and
      #player:getPile("tj256__wang") < #player.room.players then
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
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = wangyuan.name,
      prompt = "#tj256__wangyuan-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local names = {}
    for _, id in ipairs(player:getPile("tj256__wang")) do
      table.insertIfNeed(names, Fk:getCardById(id, true).trueName)
    end
    local cards = table.filter(room.draw_pile, function(id)
      local card = Fk:getCardById(id)
      return card.type ~= Card.TypeEquip and not table.contains(names, card.trueName)
    end)
    if #cards > 0 then
      player:addToPile("tj256__wang", room:tableRandomPick(cards), true, wangyuan.name)
    end
  end,
})

-- AI: a free card on the pile, always take it
wangyuan:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return wangyuan
