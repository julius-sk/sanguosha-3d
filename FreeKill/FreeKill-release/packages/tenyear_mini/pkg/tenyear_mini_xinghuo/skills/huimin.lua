
local huimin = fk.CreateSkill {
  name = "ty_m__huimin",
}

Fk:loadTranslationTable{
  ["ty_m__huimin"] = "惠民",
  [":ty_m__huimin"] = "结束阶段，你可以摸三张牌并展示X张手牌（X为手牌数小于体力值的角色数），"..
  "然后从你指定的一名角色开始，这些角色依次选择并获得其中一张。",

  ["#ty_m__huimin-invoke"] = "惠民：摸三张牌并展示手牌，令手牌数小于体力值的角色获得",
  ["#ty_m__huimin-show"] = "惠民：请展示%arg张手牌，从你指定的角色开始，手牌数小于体力值的角色依次获得其中一张",
  ["#ty_m__huimin-choose"] = "惠民：指定第一个选牌的角色",

  ["$ty_m__huimin1"] = "悬壶济世，施医救民。",
  ["$ty_m__huimin2"] = "心系百姓，惠布山阳。",
}

huimin:addEffect(fk.EventPhaseStart, {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(huimin.name) and player.phase == Player.Finish
  end,
  on_cost = function (self, event, target, player, data)
    return player.room:askToSkillInvoke(player, {
      skill_name = huimin.name,
      prompt = "#ty_m__huimin-invoke",
    })
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    player:drawCards(3, huimin.name)
    if player.dead or player:isKongcheng() then return end
    local targets = table.filter(room:getAlivePlayers(false), function(p)
      return p:getHandcardNum() < p.hp
    end)
    if #targets == 0 then return end
    local cards = room:askToCards(player, {
      min_num = #targets,
      max_num = #targets,
      include_equip = false,
      skill_name = huimin.name,
      prompt = "#ty_m__huimin-show:::" .. #targets,
      cancelable = false,
    })
    player:showCards(cards)
    if player.dead or player:isKongcheng() then return end
    targets = table.filter(targets, function (p)
      return not p.dead
    end)
    if #targets == 0 then return end
    local temp = room:askToChoosePlayers(player, {
      skill_name = huimin.name,
      min_num = 1,
      max_num = 1,
      targets = targets,
      prompt = "#ty_m__huimin-choose",
      cancelable = false,
    })[1]
    while #cards > 0 and #targets > 0 and not player.dead do
      if table.contains(targets, temp) then
        table.removeOne(targets, temp)
        local card = room:askToChooseCard(temp, {
          target = player,
          flag = { card_data = {{ huimin.name, cards }} },
          skill_name = huimin.name,
        })
        table.removeOne(cards, card)
        room:obtainCard(temp, card, true, fk.ReasonPrey, temp, huimin.name)
        cards = table.filter(cards, function(id)
          return table.contains(player:getCardIds("h"), id)
        end)
      end
      temp = temp:getNextAlive()
    end
  end,
})

return huimin
