local xiangyi = fk.CreateSkill {
  name = "xiangyi",
  max_branches_use_time = {
    ["choice1"] = {
      [Player.HistoryTurn] = 1
    },
    ["choice2"] = {
      [Player.HistoryTurn] = 1
    },
  }
}

Fk:loadTranslationTable{
  ["xiangyi"] = "向义",
  [":xiangyi"] = "每回合各限一次，当“违器”角色造成伤害后，你可以摸两张牌；"..
  "当你于回合外造成伤害后，你可以令“违器”角色将手牌摸至X张（X为你的手牌数且至多为5）。",

  ["#xiangyi1-invoke"] = "向义：你可以摸两张牌",
  ["#xiangyi2-invoke"] = "向义：是否令 %dest 摸牌？",

  ["$xiangyi1"] = "天命尚且在汉，岂能轻易动摇？",
  ["$xiangyi2"] = "以曹代汉，必遭万世骂名！"
}

xiangyi:addEffect(fk.Damage, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(xiangyi.name) and target and player:getMark("@[chara]weiqi") ~= 0 then
      if player:getMark("@[chara]weiqi") == target.id then
        return xiangyi:withinBranchTimesLimit(player, "choice1", Player.HistoryTurn)
      elseif target == player and player.room:getCurrent() ~= player then
        return xiangyi:withinBranchTimesLimit(player, "choice2", Player.HistoryTurn) and
          player.room:getPlayerById(player:getMark("@[chara]weiqi")):getHandcardNum() < math.min(player:getHandcardNum(), 5)
      end
    end
  end,
  on_cost = function(self, event, target, player, data)
    local room = player.room
    local prompt = "#xiangyi1-invoke"
    if target == player then
      prompt = "#xiangyi2-invoke::"..player:getMark("@[chara]weiqi")
    end
    if room:askToSkillInvoke(player, {
      skill_name = xiangyi.name,
      prompt = prompt,
    }) then
      if target == player then
        event:setCostData(self, { history_branch = "choice2", tos = { room:getPlayerById(player:getMark("@[chara]weiqi")) } })
      else
        event:setCostData(self, { history_branch = "choice1" })
      end
      return true
    end
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    if target == player then
      local to = room:getPlayerById(player:getMark("@[chara]weiqi"))
      local n = math.min(player:getHandcardNum(), 5) - to:getHandcardNum()
      to:drawCards(n, xiangyi.name)
    else
      player:drawCards(2, xiangyi.name)
    end
  end,
}, { check_skill_limit = true })

return xiangyi
