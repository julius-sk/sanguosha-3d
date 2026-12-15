-- General: tj081__shiguoyuan (势国渊)  Skill: 陈赦
-- adapted from mobile/pkg/mobile_bingshi/skills/chenshe.lua (FreeKill community package, GPL-3.0)

local tj081__chenshe = fk.CreateSkill {
  name = "tj081__chenshe",
}

Fk:loadTranslationTable{
  ["tj081__chenshe"] = "陈赦",
  [":tj081__chenshe"] = "当一名角色进入濒死状态时，你可以依次重铸你、其、伤害来源的各一张牌，若这些角色均因此被重铸了牌且这些牌的花色均相同，其将体力回复至体力上限，然后你失去此技能。",

  ["#tj081__chenshe-invoke"] = "陈赦：你可依次重铸你、%src、%dest各一张牌，若花色相同则%src回复满体力",
  ["#tj081__chenshe-invokeNoSource"] = "陈赦：你可依次重铸你、%src各一张牌（没有伤害来源，无法令其回复体力）",
  ["#tj081__chenshe-discard"] = "陈赦：请选择 %dest 的一张牌重铸，当前花色：%arg",
  ["tj081__chenshe_none"] = "无",

}

tj081__chenshe:addEffect(fk.EnterDying, {
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(tj081__chenshe.name) and
      (
        not player:isNude() or
        (target:isAlive() and not target:isNude()) or
        (data.damage and data.damage.from and not data.damage.from:isNude())
      )
  end,
  on_cost = function(self, event, target, player, data)
    local prompt = (data.damage and data.damage.from) and
      ("#tj081__chenshe-invoke:" .. target.id .. ":" .. data.damage.from.id) or
      ("#tj081__chenshe-invokeNoSource:" .. target.id)
    return player.room:askToSkillInvoke(
      player,
      {
        skill_name = tj081__chenshe.name,
        prompt = prompt,
      }
    )
  end,
  on_use = function(self, event, target, player, data)
    ---@type string
    local skillName = tj081__chenshe.name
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
          local ids = room:askToCards(
            p,
            {
              min_num = 1,
              max_num = 1,
              skill_name = skillName,
              include_equip = true,
              prompt = "#tj081__chenshe-discard::" .. p.id .. (#suitsDiscard > 0 and ":" .. suitsPrompt or ":tj081__chenshe_none"),
              cancelable = false,
            }
          )

          if #ids > 0 then
            id = ids[1]
          end
        else
          id = room:askToChooseCard(
            player,
            {
              target = p,
              flag = "he",
              skill_name = skillName,
              prompt = "#tj081__chenshe-discard::" .. p.id .. (#suitsDiscard > 0 and ":" .. suitsPrompt or ":tj081__chenshe_none"),
            }
          )
        end

        if id then
          table.insert(suitsDiscard, Fk:getCardById(id):getSuitString())
          -- 牌面：重铸（官方是弃置）
          room:recastCard({ id }, p, skillName)
        end
      end
    end

    if
      #suitsDiscard == 3 and
      target:isAlive() and
      table.every(suitsDiscard, function(suit) return suit ~= "nosuit" and suit == suitsDiscard[1] end)
    then
      room:recover{
        who = target,
        num = target.maxHp - target.hp,
        skillName = skillName,
        recoverBy = player,
      }

      room:handleAddLoseSkills(player, "-" .. skillName)
    end
  end,
})

-- AI：只为濒死的队友发动（成功会令其回满体力）；重铸自己的牌时挑最不值钱的
tj081__chenshe:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end
    local parts = ai.data[2]:split(":")
    local to = parts[2] and ai.room:getPlayerById(tonumber(parts[2]))
    return to ~= nil and ai:isFriend(to)
  end,
})
tj081__chenshe:addAI(Fk.Ltk.AI.newCardsStrategy {
  choose_cards = function(self, ai)
    local cards = ai:getEnabledCards()
    ai:sortCards(cards, "keep_value")
    return { cards[1] }, 1
  end,
})

return tj081__chenshe
