-- General: 贺齐 (tj235__heqi) / Skill: 英姿 (tj235__yingzi), derived skill of 绮胄 (tj235__qizhou)
-- adapted from freekill-core/standard/pkg/skills/yingzi.lua (FreeKill, GPL-3.0)
local yingzi = fk.CreateSkill {
  name = "tj235__yingzi",
}

Fk:loadTranslationTable{
  ["tj235__yingzi"] = "英姿",
  [":tj235__yingzi"] = "摸牌阶段，你可以多摸一张牌。",
}

yingzi:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 1
  end,
})

yingzi:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return yingzi
