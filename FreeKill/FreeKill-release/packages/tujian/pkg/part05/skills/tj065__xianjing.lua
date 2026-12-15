-- 曹金玉 (tj065__caojinyu) / 娴静 (tj065__xianjing)
-- adapted from tenyear/pkg/tenyear_huicui/skills/xianjing.lua (FreeKill community package, GPL-3.0)

local tj065__xianjing = fk.CreateSkill {
  name = "tj065__xianjing",
}

Fk:loadTranslationTable {
  ["tj065__xianjing"] = "娴静",
  [":tj065__xianjing"] = "准备阶段，你可以令“隅泣”中带[ ]的一个数值+1，然后若你未受伤，则你可以再令“隅泣”中带[ ]的一个数值+1。",

}

local function AddYuqi(player, skillName, num)
  local room = player.room
  local choices = {}
  local all_choices = {}
  local yuqi_initial = { 0, 2, 1, 1 }
  for i = 1, 4, 1 do
    table.insert(all_choices, "tj065__yuqi" .. i)
    if player:getMark("tj065__yuqi" .. i) + yuqi_initial[i] < 5 then
      table.insert(choices, "tj065__yuqi" .. i)
    end
  end
  if #choices > 0 then
    local choice = room:askToChoice(player, {
      choices = choices,
      skill_name = skillName,
      prompt = "#tj065__yuqi-upgrade:::" .. skillName .. ":" .. num,
      all_choices = all_choices,
    })
    room:setPlayerMark(player, choice,
      math.min(5 - yuqi_initial[table.indexOf(all_choices, choice)], player:getMark(choice) + num))
    room:setPlayerMark(player, "@tj065__yuqi",
      { player:getMark("tj065__yuqi1"),
        player:getMark("tj065__yuqi2") + 2,
        player:getMark("tj065__yuqi3") + 1,
        player:getMark("tj065__yuqi4") + 1 })
  end
end

tj065__xianjing:addEffect(fk.EventPhaseStart, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    if target == player and player:hasSkill(tj065__xianjing.name) and player.phase == Player.Start and
        player:hasSkill("tj065__yuqi", true) then
      local yuqi_initial = { 0, 2, 1, 1 }
      for i = 1, 4 do
        if player:getMark("tj065__yuqi" .. i) + yuqi_initial[i] < 5 then
          return true
        end
      end
    end
  end,
  on_use = function(self, event, target, player, data)
    AddYuqi(player, tj065__xianjing.name, 1)
    if not player:isWounded() then
      AddYuqi(player, tj065__xianjing.name, 1)
    end
  end,
})

tj065__xianjing:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj065__xianjing
