
local beige = fk.CreateSkill{
  name = "ty_m__beige",
}

Fk:loadTranslationTable{
  ["ty_m__beige"] = "悲歌",
  [":ty_m__beige"] = "当一名角色受到【杀】造成的伤害后，你可以弃置一张牌，令其进行判定，若结果为："..
  "<font color='red'>♥</font>，其回复X点体力（X为其本次受到的伤害值）；"..
  "<font color='red'>♦</font>，其摸两张牌，你摸一张牌；♣，伤害来源随机弃置两张牌；♠，你可以令伤害来源翻面。",

  ["#ty_m__beige-turnover"] = "悲歌：是否令 %dest 翻面？",

  ["$ty_m__beige1"] = "人多暴猛兮如虺蛇，控弦披甲兮为骄奢。",
  ["$ty_m__beige2"] = "两拍张弦兮弦欲绝，志摧心折兮自悲嗟。",
}

beige:addEffect(fk.Damaged, {
  anim_type = "masochism",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(beige.name) and
      data.card and data.card.trueName == "slash" and
      not data.to.dead and not player:isNude()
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
    if target.dead then return false end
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
    if not judge.results then return false end
    if table.contains(judge.results, "heart") then
      if not target.dead then
        room:recover{
          who = target,
          num = data.damage,
          recoverBy = player,
          skillName = beige.name,
        }
      end
    elseif table.contains(judge.results, "diamond") then
      if not target.dead then
        target:drawCards(2, beige.name)
      end
      if not player.dead then
        player:drawCards(1, beige.name)
      end
    elseif table.contains(judge.results, "club") then
      if data.from and not data.from:isNude() then
        local cards = table.filter(data.from:getCardIds("he"), function (id)
          return not data.from:prohibitDiscard(id)
        end)
        if #cards > 0 then
          room:throwCard(room:tableRandomPick(cards, 2), beige.name, data.from, data.from)
        end
      end
    elseif table.contains(judge.results, "spade") then
      if data.from and not data.from.dead and
        not player.dead and
        room:askToSkillInvoke(player, {
          skill_name = beige.name,
          prompt = "#ty_m__beige-turnover::"..data.from.id,
        }) then
        data.from:turnOver()
      end
    end
  end,
})

return beige
