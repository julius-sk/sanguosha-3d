-- General: 曹髦 (tj062__caomao)
-- Skill: 决进 (tj062__juejin)
-- adapted from mobile/pkg/mobile_lxxh/skills/juejin.lua (GPL-3.0)
local tj062__juejin = fk.CreateSkill {
  name = "tj062__juejin",
  tags = { Skill.Permanent, Skill.Limited },
}

Fk:loadTranslationTable{
  ["tj062__juejin"] = "决进",
  [":tj062__juejin"] = "持恒技，限定技，出牌阶段，你可以令所有角色依次将体力调整至1点并获得X点“护甲”（X为其因调整减少的体力值，你改为获得X+2点），然后令场上获得“向死存魏”光环效果直到你死亡（有点数花色的【闪】、【桃】、【酒】均视为【杀】)",

  ["#tj062__juejin"] = "决进：令所有角色将体力调整为1并转化为护甲，然后场上获得“向死存魏”光环！",
  ["@[:]tj062__juejin_aura"] = "光环",
  ["tj062__juejin_xiangsi"] = "向死存魏",
  [":tj062__juejin_xiangsi"] = "有点数花色的【闪】、【桃】、【酒】均视为【杀】。",
}

tj062__juejin:addEffect("active", {
  prompt = "#tj062__juejin",
  card_num = 0,
  target_num = 0,
  can_use = function(self, player)
    return player:usedSkillTimes(tj062__juejin.name, Player.HistoryGame) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    for _, p in ipairs(room:getAlivePlayers()) do
      if p:isAlive() then
        local diff = 1 - p.hp
        if diff ~= 0 then
          room:changeHp(p, diff, nil, tj062__juejin.name)
        end
        if p == player then
          diff = math.min(diff, 0) - 2
        end

        if diff < 0 then
          room:changeShield(p, -diff)
        end
      end
    end

    if not player.dead then
      room:setBanner("@[:]tj062__juejin_aura", "tj062__juejin_xiangsi")
      room:setBanner("tj062__juejin_owner", player.id)
      for _, p in ipairs(room.alive_players) do
        p:filterHandcards()
      end
    end
  end,
})

-- "向死存魏" aura: every Jink / Peach / Analeptic that has a suit and a number counts as Slash
tj062__juejin:addEffect("filter", {
  global = true,
  mute = true,
  card_filter = function(self, card, player)
    return card and table.contains({ "analeptic", "peach", "jink" }, card.trueName) and
      card.suit ~= Card.NoSuit and card.number > 0 and
      Fk:currentRoom():getBanner("tj062__juejin_owner") ~= nil and
      table.contains(player:getCardIds("h"), card.id)
  end,
  view_as = function(self, player, card)
    return Fk:cloneCard("slash", card.suit, card.number)
  end,
})

-- the aura ends when its owner dies
tj062__juejin:addEffect(fk.Death, {
  can_refresh = function(self, event, target, player, data)
    return target == player and player.room:getBanner("tj062__juejin_owner") == player.id
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setBanner("tj062__juejin_owner", nil)
    room:setBanner("@[:]tj062__juejin_aura", nil)
    for _, p in ipairs(room.alive_players) do
      p:filterHandcards()
    end
  end,
})

-- AI（限定技）：自己体力≤2 时发动（体力换护甲，自己多2点）
tj062__juejin:addAI(Fk.Ltk.AI.newActiveStrategy {
  think = function(self, ai)
    if ai.player.hp <= 2 then return { {}, {} }, 100 end
  end,
})

return tj062__juejin
