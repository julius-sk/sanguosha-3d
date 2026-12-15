-- General: 神典韦 (tj367__shendianwei) / Skill: 捐甲
-- adapted from tenyear/pkg/tenyear_sp/skills/juanjia.lua
local juanjia = fk.CreateSkill {
  name = "tj367__juanjia",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj367__juanjia"] = "捐甲",
  [":tj367__juanjia"] = "锁定技，游戏开始时，废除你的防具栏，然后你获得一个额外的武器栏。",

}

juanjia:addEffect(fk.GameStart, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(juanjia.name)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:abortPlayerArea(player, { Player.ArmorSlot })
    room:addPlayerEquipSlots(player, { Player.WeaponSlot })
  end,
})

return juanjia
