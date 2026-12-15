-- General: 神孙策 (tj368__shensunce)
-- Skill: 英霸 (tj368__yingba)
-- adapted from mobile/pkg/mobile_shiji/skills/yingba.lua (GPL-3.0)
local tj368__yingba = fk.CreateSkill {
  name = "tj368__yingba",
}

Fk:loadTranslationTable{
  ["tj368__yingba"] = "英霸",
  [":tj368__yingba"] = "出牌阶段限一次，你可以令一名体力上限大于1的其他角色减少1点体力上限并获得1枚“平定”标记，你对有该标记的角色使用牌无距离限制。",

  ["#tj368__yingba"] = "英霸：令一名体力上限大于1的其他角色减1点体力上限并获得1枚“平定”标记",
  ["@tj368__yingba_pingding"] = "平定",
}

tj368__yingba:addEffect("active", {
  anim_type = "offensive",
  target_num = 1,
  can_use = function(self, player)
    return player:usedSkillTimes(tj368__yingba.name, Player.HistoryPhase) == 0
  end,
  card_filter = Util.FalseFunc,
  target_filter = function(self, player, to_select, selected, selected_cards)
    return to_select ~= player and to_select.maxHp > 1
  end,
  on_use = function(self, room, effect)
    local target = effect.tos[1]
    room:changeMaxHp(target, -1)
    if not target.dead then
      room:addPlayerMark(target, "@tj368__yingba_pingding")
    end
  end,
})

tj368__yingba:addEffect("targetmod", {
  bypass_distances =  function(self, player, skill, card, to)
    return player:hasSkill(tj368__yingba.name) and card and to and to:getMark("@tj368__yingba_pingding") > 0
  end,
})

-- AI：对体力上限最低（>1）的敌人发动，越接近击杀越好
tj368__yingba:addAI(Fk.Ltk.AI.newActiveStrategy {
  use_priority = 8,
  think = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p.maxHp < best.maxHp or
          (p.maxHp == best.maxHp and p.hp > best.hp)) then
        best = p
      end
    end
    if best then return { {}, { best } }, 100 end
  end,
})

return tj368__yingba
