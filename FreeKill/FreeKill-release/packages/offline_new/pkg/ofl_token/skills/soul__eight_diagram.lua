local skill = fk.CreateSkill {
  name = "#soul__eight_diagram_skill",
  attached_equip = "soul__eight_diagram",
}

---@type AskForCardFunc
local spec = function(self, event, target, player, data)
  local room = player.room
  if table.find(room.players, function (p)
    return p.dead
  end) then
    local targets = table.map(table.filter(room.players, function(p)
      return p.dead
    end), function(p)
      return "seat#" .. tostring(p.seat)
    end)
    local choice = room:askToChoice(player, {
      choices = targets,
      skill_name = skill.name,
      prompt = "#soul__eight_diagram-choose",
      cancelable = true,
    })
    if choice ~= "Cancel" then
      for _, p in ipairs(room.players) do
        if p.seat == tonumber(string.sub(choice, 6)) then
          room:doIndicate(player, { p })
          room:askToGuanxing(p, {
            cards = room:getNCards(3),
            skill_name = skill.name,
          })
          break
        end
      end
    end
  end
  local judgeData = {
    who = player,
    reason = skill.name,
    pattern = ".|.|red",
  }
  room:judge(judgeData)

  if judgeData:matchPattern() then
    local new_card = Fk:cloneCard("jink")
    new_card.skillName = "soul__eight_diagram"
    local result = {
      from = player,
      card = new_card,
    }
    if event:isInstanceOf(fk.AskForCardUse) then
      result.tos = {}
    end
    data.result = result

    return true
  end
end
skill:addEffect(fk.AskForCardUse, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
      Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none") and
      not player:prohibitUse(Fk:cloneCard("jink")) and
      (data.extraData == {} or data.extraData.not_passive ~= true)
  end,
  on_use = spec,
})

skill:addEffect(fk.AskForCardResponse, {
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(skill.name) and
        Exppattern:Parse(data.pattern):matchExp("jink|0|nosuit|none") and
        not player:prohibitResponse(Fk:cloneCard("jink"))
  end,
  on_use = spec,
})

skill:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = Util.TrueFunc,
})

return skill
