-- General: 神孙策 (tj368__shensunce)
-- Skill: 冯河 (tj368__pinghe)
-- adapted from mobile/pkg/mobile_shiji/skills/pinghe.lua (GPL-3.0)
local tj368__pinghe = fk.CreateSkill {
  name = "tj368__pinghe",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj368__pinghe"] = "冯河",
  [":tj368__pinghe"] = "锁定技，你的手牌上限等于你已损失的体力值；当你受到其他角色造成的伤害时，若你的体力上限大于1，你将一张手牌交给一名其他角色并减少1点体力上限，然后防止此伤害，令伤害来源获得1枚“平定”标记。",

  ["#tj368__pinghe-give"] = "冯河：请交给一名其他角色一张手牌",
}

tj368__pinghe:addEffect(fk.DetermineDamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj368__pinghe.name) and
      player.maxHp > 1 and
      data.from and data.from ~= player and data.from:isAlive()
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if #room:getOtherPlayers(player, false) > 0 and not player:isKongcheng() then
      local tos, cards = room:askToChooseCardsAndPlayers(player, {
      min_card_num = 1,
      max_card_num = 1,
      min_num = 1,
      max_num = 1,
      targets = room:getOtherPlayers(player, false),
      pattern = ".|.|.|hand",
      skill_name = tj368__pinghe.name,
      prompt = "#tj368__pinghe-give",
      cancelable = false,
      })
      if tos and cards and #tos > 0 and #cards > 0 then
        room:obtainCard(tos[1], cards, false, fk.ReasonGive, player, tj368__pinghe.name)
      end
    end
    if not player.dead then
      room:changeMaxHp(player, -1)
    end
    data:preventDamage()
    if data.from and not data.from.dead then
      room:addPlayerMark(data.from, "@tj368__yingba_pingding")
    end
  end,
})
tj368__pinghe:addEffect("maxcards", {
  fixed_func = function(self, player)
    if player:hasSkill(tj368__pinghe.name) then
      return player:getLostHp()
    end
  end,
})

-- AI（必须交牌）：把最不值钱的手牌交给手牌最少的队友；没有队友时交给手牌最多的角色。
tj368__pinghe:addAI(Fk.Ltk.AI.newChooseCardsAndPlayersStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
  choose_players = function(self, ai)
    local targets, best = ai:getEnabledTargets(), nil
    for _, p in ipairs(targets) do
      if ai:isFriend(p) and (not best or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then
      for _, p in ipairs(targets) do
        if not best or p:getHandcardNum() > best:getHandcardNum() then best = p end
      end
    end
    return { best }, 1
  end,
})

return tj368__pinghe
