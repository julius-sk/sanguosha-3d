-- General: 吕玲绮 (tj327__lvlingqi) / Skill: 神威 (tj327__shenwei)
-- adapted from sp/pkg/sp/skills/shenwei.lua (FreeKill community package, GPL-3.0)
local tj327__shenwei = fk.CreateSkill {
  name = "tj327__shenwei",
  tags = { Skill.Compulsory },
}

Fk:loadTranslationTable{
  ["tj327__shenwei"] = "神威",
  [":tj327__shenwei"] = "锁定技，摸牌阶段，你多摸两张牌；你的手牌上限＋2。当你造成或受到伤害后，将【束发紫金冠】【玲珑狮蛮带】【红棉百花袍】【无双方天戟】中的随机一件置入你的空置装备栏（离开你的装备区后销毁）。",
}

tj327__shenwei:addEffect(fk.DrawNCards, {
  anim_type = "drawcard",
  on_use = function(self, event, target, player, data)
    data.n = data.n + 2
  end,
})

tj327__shenwei:addEffect("maxcards", {
  correct_func = function(self, player)
    if player:hasSkill(tj327__shenwei.name) then
      return 2
    end
  end,
})

-- 图鉴版新增：造成或受到伤害后，四件专属装备随机一件置入空置装备栏（离开装备区后销毁，销毁后可以再次获得）
-- 装备的印制方式同 ol/pkg/qifu/skills/zhuangrong.lua
local shenwei_equips = {
  {"golden_coronet", Card.Diamond, 12},
  {"lion_belt", Card.Spade, 2},
  {"red_robe", Card.Club, 1},
  {"matchless_halberd", Card.Diamond, 12},
}

local function candidates(player)
  local room = player.room
  local ids = room:prepareDeriveCards(table.filter(shenwei_equips, function(e)
    return Fk.all_card_types[e[1]] ~= nil
  end), "tj327__shenwei_derivecards")
  return table.filter(ids, function(id)
    return room:getCardArea(id) == Card.Void and player:hasEmptyEquipSlot(Fk:getCardById(id).sub_type)
  end)
end

local equip_spec = {
  anim_type = "defensive",
  can_trigger = function(self, event, target, player, data)
    return target == player and player:hasSkill(tj327__shenwei.name) and #candidates(player) > 0
  end,
  on_cost = Util.TrueFunc,
  on_use = function(self, event, target, player, data)
    local room = player.room
    local ids = candidates(player)
    if #ids == 0 then return end
    room:moveCardTo(table.random(ids), Card.PlayerEquip, player, fk.ReasonPut, tj327__shenwei.name, nil, true, player,
      MarkEnum.DestructOutMyEquip)
  end,
}
tj327__shenwei:addEffect(fk.Damage, equip_spec)
tj327__shenwei:addEffect(fk.Damaged, equip_spec)

return tj327__shenwei
