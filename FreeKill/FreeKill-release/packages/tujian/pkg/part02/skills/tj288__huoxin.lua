-- General: 乐邹氏 (tj288__lezoushi) / Skill: 惑心 (tj288__huoxin)
-- adapted from tenyear/pkg/tenyear_huicui/skills/huoxin.lua (FreeKill community package, GPL-3.0)
local huoxin = fk.CreateSkill {
  name = "tj288__huoxin"
}

Fk:loadTranslationTable{
  ["tj288__huoxin"] = "惑心",
  [":tj288__huoxin"] = "当你使用或打出非装备牌时，你可以展示一名其他角色的一张手牌。若此牌为“筝”牌，则你可以获得此牌，否则你将此牌标记为“筝”牌（若此牌与你使用的牌花色相同，你可以获得之）。当你通过此技能获得牌时，若你的手牌中红色牌数等于黑色牌数，你摸1张牌。",

  ["#tj288__huoxin-choose"] = "惑心：你可以选择一名角色，展示其一张手牌标记为“筝”",
  ["#tj288__huoxin-prey"] = "惑心：是否获得 %dest 展示的%arg？",

}

local spec = {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huoxin.name) and
      data.card.type ~= Card.TypeEquip and
      table.find(player.room:getOtherPlayers(player, false), function (p)
        return not p:isKongcheng()
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local targets = table.filter(room:getOtherPlayers(player, false), function (p)
      return not p:isKongcheng()
    end)
    local to = room:askToChoosePlayers(player, {
      targets = targets,
      min_num = 1,
      max_num = 1,
      skill_name = huoxin.name,
      prompt = "#tj288__huoxin-choose",
      cancelable = true,
    })
    if #to > 0 then
      event:setCostData(self, {tos = to})
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]
    local id = room:askToChooseCard(player, {
      target = to,
      flag = "h",
      skill_name = huoxin.name,
    })
    to:showCards(id)
    if to.dead or not table.contains(to:getCardIds("h"), id) then return end
    local card = Fk:getCardById(id)
    local yes = true
    if card:getMark("tj288__yunzheng") == 0 then
      yes = false
      room:setCardMark(card, "tj288__yunzheng", 1)
      if table.find(room.alive_players, function (p)
        return p:hasSkill("tj288__yunzheng", true)
      end) then
        room:setCardMark(card, "@@tj288__yunzheng-inhand", 1)
        room:addPlayerMark(to, "@tj288__yunzheng")
      end
    end
    if not player.dead and (yes or card:compareSuitWith(data.card)) and
      room:askToSkillInvoke(player, {
        skill_name = huoxin.name,
        prompt = "#tj288__huoxin-prey::"..to.id..":"..card:toLogString(),
      }) then
      room:obtainCard(player, id, true, fk.ReasonPrey, player, huoxin.name)
      if not player.dead and table.contains(player:getCardIds("h"), id) then
        local red = #table.filter(player:getCardIds("h"), function (cid)
          return Fk:getCardById(cid).color == Card.Red
        end)
        local black = #table.filter(player:getCardIds("h"), function (cid)
          return Fk:getCardById(cid).color == Card.Black
        end)
        if red == black then
          player:drawCards(1, huoxin.name)
        end
      end
    end
  end,
}

huoxin:addEffect(fk.CardUsing, spec)
huoxin:addEffect(fk.CardResponding, spec)

-- AI: look into the enemy with the most hand cards; take the card only from enemies
huoxin:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and (not best or p:getHandcardNum() > best:getHandcardNum()) then best = p end
    end
    return best and { best } or {}, 1
  end,
})
huoxin:addAI(Fk.Ltk.AI.newInvokeStrategy {
  think = function(self, ai)
    if not ai.data[2] then return true end  -- 预亮技（如评鉴/盈门借来）消耗已答应后的无 prompt 二次确认 (tujian: pre-show)
    local to = ai.room:getPlayerById(tonumber(ai.data[2]:split(":")[3]))
    return to ~= nil and ai:isEnemy(to)
  end,
})

return huoxin
