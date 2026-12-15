local wd__suli = fk.CreateSkill {
  name = "wd__suli"
}

Fk:loadTranslationTable{
  ['wd__suli'] = '肃吏',
  ['#wd__suli-draw'] = '肃吏：你可以将手牌摸至体力值',
  ['#wd__suli-discard'] = '肃吏：你可以将手牌弃至体力值，然后弃置至多弃牌数的其他角色各一张牌',
  ['#wd__suli-choose'] = '肃吏：你可以弃置至多%arg名角色各一张牌',
  [':wd__suli'] = '出牌阶段限一次，你可以将手牌摸或弃至体力值；若为弃置，你可以弃置至多你弃牌张数的其他角色各一张牌。',
}

wd__suli:addEffect('active', {
  anim_type = "control",
  card_num = 0,
  target_num = 0,
  prompt = function(self, player)
    if player:getHandcardNum() > player.hp then
      return "#wd__suli-draw"
    else
      return "#wd__suli-discard"
    end
  end,
  can_use = function(self, player)
    return player:usedSkillTimes(wd__suli.name, Player.HistoryPhase) == 0 and player:getHandcardNum() ~= player.hp
  end,
  card_filter = function(self, player, to_select, selected)
    return false
  end,
  on_use = function(self, room, effect)
    local player = room:getPlayerById(effect.from)
    local n = player:getHandcardNum() - player.hp
    if n > 0 then
      room:askToDiscard(player, {
        min_num = n,
        max_num = n,
        include_equip = false,
        skill_name = wd__suli.name,
        cancelable = false,
      })
      local targets = table.filter(room:getOtherPlayers(player), function(p) return not p:isNude() end)
      if #targets == 0 then return end
      local tos = room:askToChoosePlayers(player, {
        targets = targets,
        min_num = 1,
        max_num = n,
        skill_name = wd__suli.name,
        prompt = "#wd__suli-choose:::"..n,
      })
      if #tos > 0 then
        room:sortPlayersByAction(tos)
        for _, p in ipairs(tos) do
          if player.dead then break end
          if not p.dead and not p:isNude() then
            local c = room:askToChooseCard(player, {
              target = p,
              flag = "he",
              skill_name = wd__suli.name,
            })
            room:throwCard({c}, wd__suli.name, p, player)
          end
        end
      end
    else
      player:drawCards(-n, wd__suli.name)
    end
  end,
})

return wd__suli
