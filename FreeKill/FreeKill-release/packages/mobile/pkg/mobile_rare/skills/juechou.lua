
local juechou = fk.CreateSkill {
  name = "juechou",
  tags = { Skill.Limited },
}

Fk:loadTranslationTable {
  ["juechou"] = "决仇",
  [":juechou"] = "限定技，出牌阶段，你可以令距离1以内的所有角色各将体力上限调整至与体力值相同。",

  ["#juechou"] = "决仇：令距离1以内的角色将体力上限减至体力值！",

  ["$juechou1"] = "一族之血尽洒许都，不雪此仇誓不为人！",
  ["$juechou2"] = "每思此仇眦目裂齿，纵归九泉何面亲族？",
}

juechou:addEffect("active", {
  anim_type = "offensive",
  prompt = "#juechou",
  can_use = function(self, player)
    return player:usedSkillTimes(juechou.name, Player.HistoryGame) == 0
  end,
  target_filter = Util.FalseFunc,
  card_filter = Util.FalseFunc,
  on_use = function(self, room, effect)
    local player = effect.from
    local targets = table.filter(room:getAlivePlayers(), function (p)
      return player:compareDistance(p, 1, "<=")
    end)
    for _, p in ipairs(targets) do
      if not p.dead and p.maxHp > p.hp then
        room:changeMaxHp(p, p.hp - p.maxHp)
      end
    end
  end,
})

return juechou
