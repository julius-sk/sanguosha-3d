
local yufeng = fk.CreateSkill {
  name = "ofl__yufeng",
}

Fk:loadTranslationTable{
  ["ofl__yufeng"] = "御风",
  [":ofl__yufeng"] = "出牌阶段限一次，你可以进行判定，若结果为："..
  "♠，你令一名其他角色跳过其下个回合的出牌和弃牌阶段；<font color='red'>♥</font>，你令一名其他角色跳过其下个回合的摸牌阶段；"..
  "♣或<font color='red'>♦</font>，你摸一张牌并重置〖御风〗。",

  ["#ofl__yufeng"] = "御风：进行判定，根据花色执行效果",
  ["#ofl__yufeng-play"] = "御风：令一名角色跳过其下个回合的出牌和弃牌阶段",
  ["#ofl__yufeng-draw"] = "御风：令一名角色跳过其下个回合的摸牌阶段",
  ["@@ofl__yufeng"] = "御风",
  ["@@ofl__yufeng_play"] = "跳过出弃阶段",
  ["@@ofl__yufeng_draw"] = "跳过摸牌阶段",

  ["$ofl__yufeng1"] = "广开兮天门，纷吾乘兮玄云。",
  ["$ofl__yufeng2"] = "高飞兮安翔，乘清气兮御阴阳。",
}

yufeng:addEffect("active", {
  anim_type = "control",
  card_num = 0,
  target_num = 0,
  card_filter = Util.FalseFunc,
  prompt = "#ofl__yufeng",
  can_use = function(self, player)
    return player:usedSkillTimes(yufeng.name, Player.HistoryPhase) == 0
  end,
  on_use = function(self, room, effect)
    local player = effect.from
    local judge = {
      who = player,
      reason = yufeng.name,
      pattern = {
        ["."] = "good",
        ["else"] = "bad"
      },
    }
    for _, suit in ipairs({ "heart", "diamond", "club", "spade" }) do
      judge.pattern[".|.|" .. suit] = suit
    end
    room:judge(judge)
    if player.dead then return end
    if table.contains(judge.results, "spade") then
      if #room:getOtherPlayers(player, false) > 0 then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = room:getOtherPlayers(player, false),
          skill_name = yufeng.name,
          prompt = "#ofl__yufeng-play",
          cancelable = false,
        })[1]
        room:setPlayerMark(to, "@@ofl__yufeng_play", 1)
      end
    elseif table.contains(judge.results, "heart") then
      if #room:getOtherPlayers(player, false) > 0 then
        local to = room:askToChoosePlayers(player, {
          min_num = 1,
          max_num = 1,
          targets = room:getOtherPlayers(player, false),
          skill_name = yufeng.name,
          prompt = "#ofl__yufeng-draw",
          cancelable = false,
        })[1]
        room:setPlayerMark(to, "@@ofl__yufeng_draw", 1)
      end
    else
      player:clearSkillHistory(yufeng.name, Player.HistoryPhase)
      player:drawCards(1, yufeng.name)
    end
  end,
})

yufeng:addEffect(fk.TurnStart, {
  can_refresh = function(self, event, target, player, data)
    return target == player
  end,
  on_refresh = function(self, event, target, player, data)
    local room = player.room
    if player:getMark("@@ofl__yufeng_play") > 0 then
      room:setPlayerMark(player, "@@ofl__yufeng_play", 0)
      player:skip(Player.Play)
      player:skip(Player.Discard)
    end
    if player:getMark("@@ofl__yufeng_draw") > 0 then
      room:setPlayerMark(player, "@@ofl__yufeng_draw", 0)
      player:skip(Player.Draw)
    end
  end,
})

return yufeng
