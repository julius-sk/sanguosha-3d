local wd__suqi_choose = fk.CreateSkill {
  name = "wd__suqi_choose"
}

Fk:loadTranslationTable {
  ['wd__suqi_choose'] = '肃齐',
}

wd__suqi_choose:addEffect('active', {
  mute = true,
  min_target_num = 2,
  card_num = 0,
  card_filter = function(self, player, to_select, selected)
    return false
  end,
  target_filter = function(self, player, to_select, selected)
    if to_select == player.id then return false end
    if #selected == 0 then
      return true
    else
      local target1 = Fk:currentRoom():getPlayerById(to_select)
      local target2 = Fk:currentRoom():getPlayerById(selected[1])
      return target1:getHandcardNum() == target2:getHandcardNum()
    end
  end,
})

return wd__suqi_choose
