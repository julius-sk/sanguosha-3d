local wd__moshou = fk.CreateSkill {
  name = "wd__moshou"
}

Fk:loadTranslationTable{
  ['wd__moshou'] = '墨守',
  [':wd__moshou'] = '锁定技，你不能跳过阶段。',
}

wd__moshou:addEffect(fk.EventPhaseSkipping, {
  anim_type = "defensive",
  frequency = Skill.Compulsory,
  on_use = Util.TrueFunc,
})

return wd__moshou
