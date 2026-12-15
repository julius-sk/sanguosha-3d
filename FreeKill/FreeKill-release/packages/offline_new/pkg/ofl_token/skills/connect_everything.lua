local skill = fk.CreateSkill {
  name = "connect_everything_skill",
}

local U = require "packages.offline_new.ofl_util"

skill:addEffect("cardskill", {
  prompt = "#connect_everything_skill",
  mod_target_filter = Util.TrueFunc,
  can_use = Util.CanUseToSelf,
  on_effect = function(self, room, effect)
    local target = effect.to
    local cards = {}
    for _, p in ipairs(room:getAlivePlayers()) do
      table.insertTable(cards, p:getCardIds("e"))
    end
    local result, all_cards = {}, table.simpleClone(cards)
    while #cards > 0 do
      local success, dat = room:askToUseActiveSkill(target, {
        skill_name = "#connect_everything_active",
        prompt = "#connect_everything-give",
        extra_data = {
          all_cards = all_cards,
          cards = cards,
          result = result,
        },
        no_indicate = true,
      })
      if success and dat then
        result[tostring(dat.targets[1].id)] = result[tostring(dat.targets[1].id)] or {}
        table.insert(result[tostring(dat.targets[1].id)], dat.cards[1])
        table.removeOne(cards, dat.cards[1])
        room:setCardMark(Fk:getCardById(dat.cards[1]), "@DistributionTo", Fk:translate(dat.targets[1].general))
      else
        break
      end
    end
    for _, id in ipairs(all_cards) do
      room:setCardMark(Fk:getCardById(id), "@DistributionTo", 0)
    end
    if next(result) then
      local moves = {}
      for pid, ids in pairs(result) do
        local to = room:getPlayerById(tonumber(pid))
        for _, id in ipairs(ids) do
          if room:getCardOwner(id) ~= to then
            table.insert(moves, {
              ids = { id },
              from = room:getCardOwner(id),
              fromArea = Card.PlayerEquip,
              to = to,
              toArea = Card.PlayerEquip,
              moveReason = fk.ReasonJustMove,
              skillName = skill.name,
            })
          end
        end
      end
      if #moves > 0 then
        room:moveCards(table.unpack(moves))
        for _, p in ipairs(room:getAlivePlayers()) do
          if not p.dead and
            (p.general:startsWith("mrss2__") or p.deputyGeneral:startsWith("mrss2__") or
            p.general:startsWith("mrss__") or p.deputyGeneral:startsWith("mrss__")) then
            local n = 0
            for _, move in ipairs(moves) do
              if move.from == p then
                n = n - 1
              end
              if move.to == p then
                n = n + 1
              end
            end
            n = math.min(5 - p:getMark("@!mrss_energy"), 5)
            if n > 0 then
              room:addPlayerMark(p, "@!mrss_energy", n)
            elseif n < 0 then
              U.costEnergy(p, -n, "mrss")
            end
          end
        end
      end
    end
  end,
})

skill:addAI(Fk.Ltk.AI.newCardSkillStrategy {
  keep_value = 3.9,
  use_value = 10,
  use_priority = 9.3,
})

return skill
