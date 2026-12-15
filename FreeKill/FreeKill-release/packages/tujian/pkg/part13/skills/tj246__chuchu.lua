-- General: 周妃 (tj246__zhoufei) / Skill: 楚楚 (tj246__chuchu)
-- original。伤害来源没有牌时不放；“免疫此伤害”按防止此伤害处理。
local chuchu = fk.CreateSkill{
  name = "tj246__chuchu",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj246__chuchu"] = "楚楚",
  [":tj246__chuchu"] = "锁定技，当你受到伤害时，伤害来源需将一张牌置于「箜」牌中，如果伤害值大于1，你进行判定，若为红色，你免疫此伤害。",

  ["#tj246__chuchu-put"] = "楚楚：你需将一张牌置于 %src 的「箜」牌中",
}

chuchu:addEffect(fk.DamageInflicted, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(chuchu.name) and
      ((data.from and not data.from.dead and not data.from:isNude()) or data.damage > 1)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local from = data.from
    if from and not from.dead and not from:isNude() then
      local ids = room:askToCards(from, {
        min_num = 1, max_num = 1, include_equip = true,
        skill_name = chuchu.name, prompt = "#tj246__chuchu-put:" .. player.id, cancelable = false,
      })
      if #ids > 0 then
        player:addToPile("tj246__kong", ids, true, chuchu.name, from)
      end
    end
    if data.damage > 1 and not player.dead then
      local judge = {
        who = player,
        reason = chuchu.name,
        pattern = ".|.|heart,diamond",
      }
      room:judge(judge)
      if judge.card and judge.card.color == Card.Red then
        data:preventDamage()
      end
    end
  end,
})

-- AI（锁定技内部选择）：伤害来源放最不值钱的牌
chuchu:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    if #cards == 0 then return {}, 0 end
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return chuchu
