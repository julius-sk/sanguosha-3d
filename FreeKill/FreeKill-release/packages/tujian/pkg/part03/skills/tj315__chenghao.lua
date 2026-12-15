-- General: tj315__simahui (司马徽)  Skill: 称好
-- adapted from tenyear/pkg/tenyear_huicui/skills/chenghao.lua (FreeKill community package, GPL-3.0)

local tj315__chenghao = fk.CreateSkill {
  name = "tj315__chenghao",
}

Fk:loadTranslationTable{
  ["tj315__chenghao"] = "称好",
  [":tj315__chenghao"] = "当一名角色受到属性伤害后，若其已横置且是伤害传导的起点，你可以观看牌堆顶的X+1张牌并分配给任意角色（X为横置的角色数）。",

}

tj315__chenghao:addEffect(fk.Damaged, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj315__chenghao.name) and data.damageType ~= fk.NormalDamage and data.beginnerOfTheDamage and
      not data.chain and not target.dead
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local n = 1 + #table.filter(room.alive_players, function(p)
      return p.chained
    end)
    local cards = room:getNCards(n)
    room:askToYiji(player, {
      cards = cards,
      targets = room.alive_players,
      skill_name = tj315__chenghao.name,
      min_num = #cards,
      max_num = #cards,
      expand_pile = cards,
    })
  end,
})

tj315__chenghao:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
-- 分配：全部给手牌最少的友方（含自己）
tj315__chenghao:addAI(Fk.Ltk.AI.newYijiStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return nil, 0 end
    return cards, 1
  end,
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (best == nil or p:getHandcardNum() < best:getHandcardNum()) then best = p end
    end
    if not best then return nil, 0 end
    return { best }, 1
  end,
})

return tj315__chenghao
