
local beige = fk.CreateSkill {
  name = "ofl_ex__beige",
  related_skills = { "quzhong" },
}

Fk:loadTranslationTable{
  ["ofl_ex__beige"] = "悲歌",
  [":ofl_ex__beige"] = "一名角色受到【杀】的伤害后，你可以弃置一张牌令其判定："..
  "<font color='red'>♥</font>，其回复X点体力（X为其本次受到伤害值）；"..
  "<font color='red'>♦</font>，其摸三张牌；♣，伤害来源弃置两张牌；♠，伤害来源翻面。"..
  "因此判定四种花色后，你获得〖曲终〗。",

  ["$ofl_ex__beige1"] = "悲歌可以当泣，远望可以当归。",
  ["$ofl_ex__beige2"] = "制兹八拍兮拟排忧，何知曲成兮心转愁。",
}

beige:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(beige.name) and
      data.card and data.card.trueName == "slash" and not data.to.dead and not player:isNude()
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local card = room:askToDiscard(player, {
      min_num = 1,
      max_num = 1,
      include_equip = true,
      skill_name = beige.name,
      cancelable = true,
      prompt = "#beige-invoke::"..target.id,
      skip = true,
    })
    if #card > 0 then
      event:setCostData(self, { tos = { target }, cards = card })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    room:throwCard(event:getCostData(self).cards, beige.name, player, player)
    if target.dead then return end
    local judge = {
      who = target,
      reason = beige.name,
      pattern = {
        ["."] = "good",
        ["else"] = "bad"
      },
    }
    for _, suit in ipairs({ "heart", "diamond", "club", "spade" }) do
      judge.pattern[".|.|" .. suit] = suit
    end
    room:judge(judge)
    if not judge.results then return end
    if not player.dead then
      local mark = player:getTableMark(beige.name)
      table.insertTableIfNeed(mark, judge.results)
      table.removeOne(mark, "nosuit")
      room:setPlayerMark(player, beige.name, mark)
      if #mark == 4 then
        room:handleAddLoseSkills(player, "quzhong")
      end
    end
    local from, to = data.from, target
    if table.contains(data.card.skillNames, "quzhong") then
      from, to = target, data.from
    end
    if table.contains(judge.results, "heart") then
      if to and not to.dead then
        room:recover{
          who = to,
          num = data.damage,
          recoverBy = player,
          skillName = beige.name,
        }
      end
    elseif table.contains(judge.results, "diamond") then
      if to and not to.dead then
        to:drawCards(3, beige.name)
      end
    elseif table.contains(judge.results, "club") then
      if from and not from.dead then
        room:askToDiscard(from, {
          min_num = 2,
          max_num = 2,
          include_equip = true,
          skill_name = beige.name,
          cancelable = false,
        })
      end
    elseif table.contains(judge.results, "spade") then
      if from and not from.dead then
        data.from:turnOver()
      end
    end
  end,
})

return beige
