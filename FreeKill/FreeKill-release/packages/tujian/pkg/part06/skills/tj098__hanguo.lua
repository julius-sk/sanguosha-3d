-- General: tj098__moguanyu (魔关羽)  Skill: tj098__hanguo (撼国)
-- adapted from sxrm/pride/skills/hanguo.lua
local hanguo = fk.CreateSkill {
  name = "tj098__hanguo",
}

Fk:loadTranslationTable{
  ["tj098__hanguo"] = "撼国",
  [":tj098__hanguo"] = "每轮开始时，你可以扣置一名上轮未以此法选择过的其他角色所有牌直到本轮结束，本轮内：你对其使用的【杀】对其造成伤害后其死亡；其可以发动无势力限制的“护驾”且响应的角色获得你一张牌。",

  ["#tj098__hanguo-choose"] = "撼国：你可选择一名角色，本轮扣置其所有牌，且令其本轮具有特殊效果",
}

hanguo:addEffect(fk.RoundStart, {
  can_trigger = function(self, event, target, player, data)
    return
      player:hasSkill(hanguo.name) and
      table.find(player.room.alive_players, function(p)
        return p ~= player and player:getMark("tj098__hanguo_targeted-round") ~= p.id
      end)
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room

    local targets = table.filter(room.alive_players, function(p)
      return p ~= player and player:getMark("tj098__hanguo_targeted-round") ~= p.id
    end)

    if #targets == 0 then
      return false
    end

    local tos = room:askToChoosePlayers(
      player,
      {
        min_num = 1,
        max_num = 1,
        targets = targets,
        skill_name = hanguo.name,
        prompt = "#tj098__hanguo-choose",
      }
    )

    if #tos > 0 then
      room:setPlayerMark(player, "tj098__hanguo_targeted", tos[1].id)
      event:setCostData(self, { tos = tos })
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local to = event:getCostData(self).tos[1]

    if to:isAlive() and not to:isNude() then
      to:addToPile("$tj098__hanguo", to:getCardIds("he"), false, hanguo.name, player)
    end

    room:setPlayerMark(player, "tj098__hanguo_target-round", to.id)
  end,

  can_refresh = function(self, event, target, player, data)
    return player:getMark("tj098__hanguo_targeted") ~= 0
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    room:setPlayerMark(player, "tj098__hanguo_targeted-round", player:getMark("tj098__hanguo_targeted"))
    room:setPlayerMark(player, "tj098__hanguo_targeted", 0)
  end,
})

hanguo:addEffect(fk.RoundEnd, {
  mute = true,
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    return #player:getPile("$tj098__hanguo") > 0
  end,
  on_use = function(self, event, target, player, data)
    player.room:obtainCard(player, player:getPile("$tj098__hanguo"), false, fk.ReasonPrey, player, hanguo.name)
  end,
})

hanguo:addEffect(fk.Damage, {
  anim_type = "offensive",
  is_delay_effect = true,
  can_trigger = function(self, event, target, player, data)
    if
      not (
        target == player and
        data.card and
        data.card.trueName == "slash" and
        data.to:isAlive() and
        player:getMark("tj098__hanguo_target-round") == data.to.id
      )
    then
      return false
    end

    local use = player.room.logic:getCurrentEvent():findParent(GameEvent.UseCard)
    return use and use.data.from == player and table.contains(use.data.tos, data.to)
  end,
  on_use = function(self, event, target, player, data)
    player.room:killPlayer{ who = data.to }
  end,
})

local spec = {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return
      target == player and
      table.find(player.room.alive_players, function(p)
        return p:getMark("tj098__hanguo_target-round") == player.id
      end) and
      Exppattern:Parse(data.pattern):matchExp("jink") and
      (data.extraData == nil or data.extraData.hujia_ask == nil)
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if p:isAlive() then
        local params = { ---@type AskToUseCardParams
          skill_name = "jink",
          pattern = "jink",
          prompt = "#hujia-ask:" .. player.id,
          cancelable = true,
          extra_data = { hujia_ask = true }
        }
        local respond = room:askToResponse(p, params)
        if respond then
          respond.skipDrop = true
          room:responseCard(respond)
          for _, source in ipairs(room:getAlivePlayers()) do
            if source:isAlive() and source:getMark("tj098__hanguo_target-round") == player.id then
              local toObtain
              if source == p then
                if #source:getCardIds("e") > 0 then
                  toObtain = room:askToChooseCard(p, {
                    target = source,
                    flag = "e",
                    skill_name = "hujia",
                  })
                end
              elseif not source:isNude() then
                room:doIndicate(p, { source })
                toObtain = room:askToChooseCard(p, {
                  target = source,
                  flag = "he",
                  skill_name = "hujia",
                })
              end
              if toObtain then
                room:obtainCard(p, toObtain, false, fk.ReasonPrey, p, "hujia")
              end
            end
          end
          if not respond.nullified then
            local new_card = Fk:cloneCard("jink")
            new_card.skillName = "hujia"
            new_card:addSubcards(room:getSubcardsByRule(respond.card, { Card.Processing }))
            local result = {
              from = player,
              card = new_card,
            }
            if event == fk.AskForCardUse then
              result.tos = {}
            end
            data.result = result
            return true
          else
            room:moveCards({
              ids = room:getSubcardsByRule(respond.card, { Card.Processing }),
              toArea = Card.DiscardPile,
              moveReason = fk.ReasonResponse,
            })
          end
        end
      end
    end
  end,
}

hanguo:addEffect(fk.AskForCardUse, spec)
hanguo:addEffect(fk.AskForCardResponse, spec)

-- AI (batch3): lock away the cards of the enemy holding the most cards; as that target, always try 护驾.
hanguo:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local best, n = nil, -1
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isEnemy(p) and #p:getCardIds("he") > n then best, n = p, #p:getCardIds("he") end
    end
    if best then return { best }, 1 end
    return {}, 0
  end,
})
hanguo:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })

return hanguo
