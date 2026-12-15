-- General: 曹冲 (tj029__caochong) / Skill: 称象 (tj029__chengxiang)
-- adapted from ol/pkg/ol_exyj/skills/chengxiang.lua (FreeKill community package, GPL-3.0)
local chengxiang = fk.CreateSkill{
  name = "tj029__chengxiang",
}

Fk:loadTranslationTable{
  ["tj029__chengxiang"] = "称象",
  [":tj029__chengxiang"] = "当你受到1点伤害后，你可以亮出牌堆顶的四张牌，获得其中任意张点数和小于等于13的牌；若获得的牌点数和恰好为13，你复原武将牌且下次发动“称象”多亮出一张牌。",

}

chengxiang:addEffect(fk.Damaged, {
  anim_type = "masochism",
  trigger_times = function(self, event, target, player, data)
    return data.damage
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local num = 4
    if player:getMark(chengxiang.name) > 0 then
      num = 5
      room:setPlayerMark(player, chengxiang.name, 0)
    end
    local cards = room:getNCards(num)
    room:turnOverCardsFromDrawPile(player, cards, chengxiang.name)
    -- 锻体：体力值全场最低 -> 继续亮牌直到亮出【桃】或【酒】；全场最高 -> 直到亮出武器牌或伤害牌（最多再亮 30 张兜底）
    if player:hasSkill("tj029__duanti") then
      local others = room:getOtherPlayers(player, false)
      local lowest = table.every(others, function(p) return p.hp >= player.hp end)
      local highest = table.every(others, function(p) return p.hp <= player.hp end)
      local function hit(id)
        local c = Fk:getCardById(id)
        if lowest and (c.trueName == "peach" or c.trueName == "analeptic") then return true end
        if highest and (c.sub_type == Card.SubtypeWeapon or c.is_damage_card) then return true end
        return false
      end
      if (lowest or highest) and not table.find(cards, hit) then
        for _ = 1, 30 do
          local more = room:getNCards(1)
          if #more == 0 then break end
          room:turnOverCardsFromDrawPile(player, more, chengxiang.name)
          table.insert(cards, more[1])
          if hit(more[1]) then break end
        end
        num = #cards
      end
    end
    local get = room:askToArrangeCards(player, {
      skill_name = chengxiang.name,
      card_map = {cards},
      prompt = "#chengxiang-choose",
      free_arrange = false,
      box_size = 0,
      max_limit = {num, num},
      min_limit = {0, 1},
      poxi_type = "chengxiang",
      default_choice = {{}, {cards[1]}},
    })[2]
    local n = 0
    for _, id in ipairs(get) do
      n = n + Fk:getCardById(id).number
    end
    if n == 13 then
      room:setPlayerMark(player, chengxiang.name, 1)
      player:reset() -- 图鉴版：复原武将牌
    end
    room:moveCardTo(get, Player.Hand, player, fk.ReasonJustMove, chengxiang.name, nil, true, player)
    room:cleanProcessingArea(cards, chengxiang.name)
  end
})

chengxiang:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return chengxiang
