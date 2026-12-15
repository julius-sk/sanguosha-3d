
local zhenglong = fk.CreateSkill {
  name = "zhenglong",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["zhenglong"] = "争龙",
  [":zhenglong"] = "锁定技，每回合你手牌数首次变为1时，其他角色须喊出“我才是奶龙”，"..
  "你和最先说完的角色依次获得最后说完的角色一张牌（抢答和未说的角色弃置所有手牌）。",

  ["#zhenglong-choice"] = "请喊出“我才是奶龙”！",
  ["zhenglong_chat1"] = "我才是奶龙！",
  ["zhenglong_chat2"] = "我是才奶龙！",
  ["zhenglong_chat3"] = "我也是奶龙！",
  ["zhenglong_chat4"] = "我是大奶龙！",
  ["zhenglong_chat5"] = "我奶才是龙！",
  ["zhenglong_chat6"] = "我不是奶龙！",
  ["#zhenglong-prey"] = "争龙：获得 %dest 一张牌",
}

zhenglong:addEffect(fk.AfterCardsMove, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(zhenglong.name) and player:getHandcardNum() == 1 and
      player:usedSkillTimes(zhenglong.name, Player.HistoryTurn) == 0 then
      for _, move in ipairs(data) do
        if move.from == player and
          table.find(move.moveInfo, function (info)
            return info.fromArea == Card.PlayerHand
          end) then
          return true
        end
        if move.to == player and move.toArea == Card.PlayerHand then
          return true
        end
      end
    end
  end,
  on_cost = function (self, event, target, player, data)
    event:setCostData(self, { tos = player.room:getOtherPlayers(player) })
    return true
  end,
  on_use = function (self, event, target, player, data)
    local room = player.room
    local choices = { "zhenglong_chat1", "zhenglong_chat2", "zhenglong_chat3", "zhenglong_chat4", "zhenglong_chat5", "zhenglong_chat6" }

    local req = Request:new(room:getOtherPlayers(player), "AskForChoices")
    req.focus_text = zhenglong.name
    req.receive_decode = false
    local dat = {
      choices,
      choices,
      { 1, 1 },
      true,
      zhenglong.name,
      "#zhenglong-choice",
      false,
      true,
    }
    for _, p in ipairs(room:getOtherPlayers(player)) do
      table.shuffle(dat[1])
      req:setData(p, dat)
    end
    req:ask()
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if req:getResult(p) ~= "" then
        p:chat(Fk:translate(req:getResult(p)[1]))
      end
    end
    local winners = req.winners
    if #winners > 0 then
      local victim = winners[#winners]
      for _, p in ipairs({ player, winners[1] }) do
        if not victim:isNude() and not p.dead and p ~= victim then
          room:doIndicate(p, { victim })
          local id = room:askToChooseCard(p, {
            target = victim,
            flag = "he",
            skill_name = zhenglong.name,
            prompt = "#zhenglong-prey::"..victim.id,
          })
          room:moveCardTo(id, Card.PlayerHand, p, fk.ReasonPrey, zhenglong.name, nil, false, p)
        end
      end
    end
    for _, p in ipairs(room:getOtherPlayers(player)) do
      if req:getResult(p) == "" or req:getResult(p)[1] ~= "zhenglong_chat1" then
        p:throwAllCards("h", zhenglong.name)
      end
    end
  end,
})

return zhenglong
