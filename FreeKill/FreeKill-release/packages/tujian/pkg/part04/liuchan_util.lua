-- 界刘禅：放权的「交牌并令其获得额外回合」，享乐也会用到
local M = {}

function M.doGive(player, skill_name)
  local room = player.room
  local targets = room:getOtherPlayers(player, false)
  if #targets == 0 or player.dead then return end
  local tos, cards = room:askToChooseCardsAndPlayers(player, {
    min_card_num = 0,
    max_card_num = 999,
    min_num = 1,
    max_num = 1,
    targets = targets,
    skill_name = skill_name,
    prompt = "#tj112__fangquan-choose",
    cancelable = false,
    will_throw = false,
  })
  local to = (tos and tos[1]) or targets[1]
  if cards and #cards > 0 then
    room:moveCardTo(cards, Card.PlayerHand, to, fk.ReasonGive, skill_name, nil, false, player)
  end
  if not to.dead then
    to:gainAnExtraTurn(true, skill_name)
  end
end

return M
