
local shimo = fk.CreateSkill{
  name = "ofl_qg__shimo",
}

Fk:loadTranslationTable{
  ["ofl_qg__shimo"] = "噬魔",
  [":ofl_qg__shimo"] = "当你造成或受到伤害后，你可以与手牌大于你的角色失去武将牌上前X个技能直到回合结束，然后你回复1点体力或摸X张牌"..
  "（X为造成伤害的牌名字数）",

  ["#ofl_qg__shimo-invoke"] = "噬魔：与手牌大于你的角色失去%arg个技能直到回合结束，你回复1点体力或摸%arg张牌",
}

local spec = {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(shimo.name) and
      data.card
  end,
  on_cost = function(self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = shimo.name,
      prompt = "#ofl_qg__shimo-invoke:::"..data.card:getNameLength(),
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local turn_event = room.logic:getCurrentEvent():findParent(GameEvent.Turn)
    if turn_event then
      local targets = table.filter(room.alive_players, function (p)
        return p:getHandcardNum() > player:getHandcardNum()
      end)
      table.insert(targets, player)
      room:sortByAction(targets)
      for _, p in ipairs(targets) do
        if not p.dead then
          local skills = Fk.generals[p.general]:getSkillNameList(true)
          if p.deputyGeneral ~= "" then
            table.insertTableIfNeed(skills, Fk.generals[p.deputyGeneral]:getSkillNameList(true))
          end
          skills = table.filter(skills, function(s)
            return p:hasSkill(s, true)
          end)
          local n = math.min(data.card:getNameLength(), #skills)
          skills = table.slice(skills, 1, n + 1)
          turn_event:addCleaner(function()
            room:handleAddLoseSkills(p, skills)
          end)
          room:handleAddLoseSkills(p, "-"..table.concat(skills, "|-"))
        end
      end
    end
    if player.dead then return end
    local choices = { "draw"..data.card:getNameLength() }
    if player:isWounded() then
      table.insert(choices, "recover")
    end
    if room:askToChoice(player, {
      choices = choices,
      skill_name = shimo.name,
    }) == "recover" then
      room:recover({
        who = player,
        num = 1,
        recoverBy = player,
        skillName = shimo.name,
      })
    else
      player:drawCards(data.card:getNameLength(), shimo.name)
    end
  end,
}

shimo:addEffect(fk.Damage, spec)
shimo:addEffect(fk.Damaged, spec)

return shimo
