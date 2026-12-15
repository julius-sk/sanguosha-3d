-- 曹金玉 (tj065__caojinyu) / 善身 (tj065__shanshen)
-- adapted from tenyear/pkg/tenyear_huicui/skills/shanshen.lua (FreeKill community package, GPL-3.0)

local tj065__shanshen = fk.CreateSkill {
  name = "tj065__shanshen",
}

Fk:loadTranslationTable {
  ["tj065__shanshen"] = "善身",
  [":tj065__shanshen"] = "当其他角色死亡时，你可以令“隅泣”中带[ ]的一个数值+2，然后若你未对其造成过伤害，则你回复1点体力。",

  ["#tj065__yuqi-upgrade"] = "%arg：选择令“隅泣”中的一个数字+%arg2",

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

tj065__shanshen:addEffect(fk.Death, {
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tj065__shanshen.name) and target ~= player
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if player:hasSkill("tj065__yuqi", true) then
      AddYuqi(player, tj065__shanshen.name, 2)
    end
    if player:isWounded() and
        #player.room.logic:getActualDamageEvents(1, function(e)
          local damage = e.data
          if damage.from == player and damage.to == target then
            return true
          end
        end, Player.HistoryGame) == 0 then
      room:recover {
        who = player,
        num = 1,
        recoverBy = player,
        skillName = tj065__shanshen.name,
      }
    end
  end,
})

tj065__shanshen:addAI(Fk.Ltk.AI.newInvokeStrategy{
  think = Util.TrueFunc,
})

return tj065__shanshen
