local wd__shuaiyan = fk.CreateSkill {
  name = "wd__shuaiyan"
}

Fk:loadTranslationTable{
  ['wd__shuaiyan'] = '率言',
  ['#wd__shuaiyan-invoke'] = '率言：你可以令 %dest 选择你摸一张牌或你弃置其一张牌',
  ['wd__shuaiyan_draw'] = '其摸一张牌',
  ['wd__shuaiyan_discard'] = '其弃置你一张牌',
  ['#wd__shuaiyan-choice'] = '率言：请选择 %src 执行的一项',
  [':wd__shuaiyan'] = '当其他角色于你的回合外回复体力后，你可以令该角色选择一项：1.你摸一张牌；2.你弃置其一张牌。',
}

wd__shuaiyan:addEffect(fk.HpRecover, {
  can_trigger = function(self, event, target, player)
    return player:hasSkill(wd__shuaiyan.name) and target ~= player and player.phase == Player.NotActive
  end,
  on_cost = function(self, event, target, player)
    return player.room:askToSkillInvoke(player, {
      skill_name = wd__shuaiyan.name,
      prompt = "#wd__shuaiyan-invoke::" .. target.id
    })
  end,
  on_use = function(self, event, target, player)
    local room = player.room
    room:doIndicate(player.id, {target.id})
    local choices = {"wd__shuaiyan_draw"}
    if not target:isNude() then
      table.insert(choices, "wd__shuaiyan_discard")
    end
    local choice = room:askToChoice(target, {
      choices = choices,
      skill_name = wd__shuaiyan.name,
      prompt = "#wd__shuaiyan-choice:" .. player.id
    })
    if choice == "wd__shuaiyan_draw" then
      player:drawCards(1, wd__shuaiyan.name)
    else
      local id = room:askToChooseCard(player, {
        target = target,
        flag = "he",
        skill_name = wd__shuaiyan.name
      })
      room:throwCard({id}, wd__shuaiyan.name, target, player)
    end
  end,
})

return wd__shuaiyan
