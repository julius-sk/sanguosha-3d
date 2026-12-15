
local chenshe = fk.CreateSkill {
  name = "ofl_shi__chenshe",
}

Fk:loadTranslationTable{
  ["ofl_shi__chenshe"] = "陈赦",
  [":ofl_shi__chenshe"] = "当一名其他角色进入濒死状态时，你可以依次弃置你、其、伤害来源的各一张牌，若这些角色均被因此弃置了牌且花色均相同，" ..
  "其回复所有体力。",

  ["$ofl_shi__chenshe1"] = "此等受田苏裹挟，反叛非其本意。",
  ["$ofl_shi__chenshe2"] = "汝等受曹公活命之恩，当思报国，以赎前罪。",
  ["$ofl_shi__chenshe3"] = "望曹公仁慈为念，今且赦其一死。",
}

chenshe:addEffect(fk.EnterDying, {
  anim_type = "support",
  can_trigger = function(self, event, target, player, data)
    return target ~= player and player:hasSkill(chenshe.name) and
      (not player:isNude() or (target:isAlive() and not target:isNude()) or
      (data.damage and data.damage.from and data.damage.from:isNude()))
  end,
  on_cost = function(self, event, target, player, data)
    local prompt = (data.damage and data.damage.from) and
      ("#chenshe-invoke:" .. target.id .. ":" .. data.damage.from.id) or
      ("#chenshe-invokeNoSource:" .. target.id)
    return player.room:askToSkillInvoke(player, {
      skill_name = chenshe.name,
      prompt = prompt,
    })
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = chenshe.name
    local room = player.room
    local suitsDiscard = {}
    local targets = { player, target }
    if data.damage and data.damage.from then
      table.insert(targets, data.damage.from)
    end
    for _, p in ipairs(targets) do
      if p:isAlive() and not p:isNude() then
        local suitsPrompt = table.concat(table.map(suitsDiscard, function(suit) return Fk:translate(suit) end), "、")
        local id
        if p == player then
          local ids = room:askToDiscard(p, {
            min_num = 1,
            max_num = 1,
            skill_name = skillName,
            include_equip = true,
            prompt = "#chenshe-discard::" .. p.id .. (#suitsDiscard > 0 and ":" .. suitsPrompt or ":chenshe_none"),
            cancelable = false,
            skip = true,
          })
          if #ids > 0 then
            id = ids[1]
          end
        else
          id = room:askToChooseCard(player, {
            target = p,
            flag = "he",
            skill_name = skillName,
            prompt = "#chenshe-discard::" .. p.id .. (#suitsDiscard > 0 and ":" .. suitsPrompt or ":chenshe_none"),
          })
        end

        if id then
          table.insert(suitsDiscard, Fk:getCardById(id):getSuitString())
          room:throwCard(id, skillName, p, player)
        end
      end
    end
    if #suitsDiscard == 3 and
      target:isAlive() and
      table.every(suitsDiscard, function(suit) return suit ~= "nosuit" and suit == suitsDiscard[1] end)
    then
      room:recover{
        who = target,
        num = target.maxHp - target.hp,
        skillName = skillName,
        recoverBy = player,
      }
    end
  end,
})

return chenshe
