-- General: 吴范 (tj259__wufan) / Skill: 天运
-- adapted from tenyear/pkg/tenyear_huicui/skills/tianyun.lua
local tianyun = fk.CreateSkill {
  name = "tj259__tianyun",
}

Fk:loadTranslationTable{
  ["tj259__tianyun"] = "天运",
  [":tj259__tianyun"] = "游戏开始时，你从牌堆中随机获得手牌中没有的花色的牌各一张。一名角色的回合开始时，若其座位号和游戏轮数相同，你可以观看牌堆顶的X张牌，然后将这些牌以任意顺序置于牌堆顶或牌堆底。你可以令一名角色摸X张牌（X为你手牌区中含有的牌的花色数且至少为1）。",

  ["#tj259__tianyun-choose"] = "天运：你可以令一名角色摸%arg张牌",

}

tianyun:addEffect(fk.GameStart, {
  anim_type = "drawcard",
  can_trigger = function(self, event, target, player, data)
    if player:hasSkill(tianyun.name) then
      local suits = {"spade", "heart", "club", "diamond"}
      for _, id in ipairs(player:getCardIds("h")) do
        table.removeOne(suits, Fk:getCardById(id):getSuitString())
      end
      return #suits > 0
    end
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = {"spade", "heart", "club", "diamond"}
    for _, id in ipairs(player:getCardIds("h")) do
      table.removeOne(suits, Fk:getCardById(id):getSuitString())
    end
    local cards = {}
    while #suits > 0 do
      local pattern = room:tableRandomPick(suits)
      table.removeOne(suits, pattern)
      table.insertTable(cards, room:getCardsFromPileByRule(".|.|"..pattern))
    end
    if #cards > 0 then
      room:moveCards({
        ids = cards,
        to = player,
        toArea = Card.PlayerHand,
        moveReason = fk.ReasonJustMove,
        proposer = player,
        skillName = tianyun.name,
      })
    end
  end,
})

tianyun:addEffect(fk.TurnStart, {
  anim_type = "control",
  can_trigger = function(self, event, target, player, data)
    return player:hasSkill(tianyun.name) and target.seat == player.room:getBanner("RoundCount")
  end,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local suits = {"spade", "heart", "club", "diamond"}
    for _, id in ipairs(player:getCardIds("h")) do
      table.removeOne(suits, Fk:getCardById(id):getSuitString())
    end
    local x = math.max(1, 4 - #suits)
    room:askToGuanxing(player, {
      skill_name = tianyun.name,
      cards = room:getNCards(x),
    })
    if not player.dead then
      local to = room:askToChoosePlayers(player, {
        targets = room.alive_players,
        min_num = 1,
        max_num = 1,
        prompt = "#tj259__tianyun-choose:::" .. x,
        skill_name = tianyun.name,
        cancelable = true,
      })
      if #to > 0 then
        to[1]:drawCards(x, tianyun.name)
      end
    end
  end,
})

-- AI: always look (free), then the friend with the fewest hand cards draws X.
tianyun:addAI(Fk.Ltk.AI.newInvokeStrategy { think = Util.TrueFunc })
tianyun:addAI(Fk.Ltk.AI.newChoosePlayersStrategy {
  choose_players = function(self, ai)
    local pick
    for _, p in ipairs(ai:getEnabledTargets()) do
      if ai:isFriend(p) and (not pick or p:getHandcardNum() < pick:getHandcardNum()) then pick = p end
    end
    return pick and { pick } or {}, 1
  end,
})

return tianyun
