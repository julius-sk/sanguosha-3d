-- General: tj196__luxun (陆逊)  Skill: 袭惫
-- adapted from offline_new/pkg/shzj/skills/xibei.lua (FreeKill community package, GPL-3.0)

local tj196__xibei = fk.CreateSkill {
  name = "tj196__xibei",
}

Fk:loadTranslationTable{
  ["tj196__xibei"] = "袭惫",
  [":tj196__xibei"] = "当一名其他角色从牌堆外获得牌后，你可以摸一张牌，若此时为你的出牌阶段，你可以展示一张锦囊牌，然后此牌本回合视为【绽火燎营】直到离开你的手牌区。",

  ["#tj196__xibei-show"] = "袭惫：你可以展示一张锦囊牌，将之视为【绽火燎营】直到回合结束",
  ["@@tj196__xibei-inhand-turn"] = "袭惫",
}

tj196__xibei:addEffect(fk.AfterCardsMove, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tj196__xibei.name) then
      for _, move in ipairs(data) do
        if move.to and move.to ~= player and move.toArea == Player.Hand then
          for _, info in ipairs(move.moveInfo) do
            if info.fromArea ~= Card.DrawPile then
              return true
            end
          end
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(1, tj196__xibei.name)
    if player.phase == Player.Play and not player.dead and not player:isKongcheng() then
      local card = room:askToCards(player, {
        min_num = 1,
        max_num = 1,
        include_equip = false,
        skill_name = tj196__xibei.name,
        pattern = ".|.|.|.|.|trick",
        prompt = "#tj196__xibei-show",
        cancelable = true,
      })
      if #card > 0 then
        player:showCards(card)
        if not player.dead and table.contains(player:getCardIds("h"), card[1]) then
          room:setCardMark(Fk:getCardById(card[1]), "@@tj196__xibei-inhand-turn", 1)
          -- 标记不会自动触发锁定视为（filter）重算，这里手动刷新一次手牌（官方原文件缺这一步）
          player:filterHandcards()
        end
      end
    end
  end,
})

tj196__xibei:addEffect("filter", {
  anim_type = "offensive",
  card_filter = function(self, card, player)
    return card:getMark("@@tj196__xibei-inhand-turn") > 0 and table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("burning_camp", card.suit, card.number)
  end,
})

tj196__xibei:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 只把用处小的锦囊变成【绽火燎营】
local XIBEI_JUNK = { "iron_chain", "lightning", "collateral", "amazing_grace", "god_salvation", "fire_attack" }
tj196__xibei:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    if not Fk.all_card_types["burning_camp"] then return {}, 0 end
    local pick = table.find(ai:getEnabledCards(), function(id)
      return table.contains(XIBEI_JUNK, Fk:getCardById(id).name)
    end)
    if not pick then return {}, 0 end
    return { pick }, 1
  end,
})

return tj196__xibei
