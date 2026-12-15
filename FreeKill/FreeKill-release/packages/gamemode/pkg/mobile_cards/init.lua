-- SPDX-License-Identifier: GPL-3.0-or-later

local extension = Package:new("mobile_cards", Package.CardPack)
extension.extensionName = "gamemode"

extension:loadSkillSkelsByPath("./packages/gamemode/pkg/mobile_cards/skills")

Fk:loadTranslationTable{
  ["mobile_cards"] = "手杀卡牌",
}

local hit_when_down = fk.CreateCard{
  name = "hit_when_down",
  type = Card.TypeTrick,
  skill = "hit_when_down_skill",
}
extension:addCardSpec("hit_when_down", Card.Spade, 2)
extension:addCardSpec("hit_when_down", Card.Spade, 9)
extension:addCardSpec("hit_when_down", Card.Spade, 10)
Fk:loadTranslationTable{
  ["hit_when_down"] = "落井下石",
  [":hit_when_down"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名角色<br/>"..
  "<b>效果</b>：当目标角色下次受到伤害后，其失去等量的体力。",

  ["hit_when_down_skill"] = "落井下石",
  ["#hit_when_down_skill"] = "令一名角色下次受到伤害后，其失去等量的体力",
  ["@hit_when_down"] = "落井下石",
}

local icing_on_cake = fk.CreateCard{
  name = "icing_on_cake",
  type = Card.TypeTrick,
  skill = "icing_on_cake_skill",
}
extension:addCardSpec("icing_on_cake", Card.Heart, 1)
extension:addCardSpec("icing_on_cake", Card.Diamond, 12)
extension:addCardSpec("icing_on_cake", Card.Club, 13)
Fk:loadTranslationTable{
  ["icing_on_cake"] = "锦上添花",
  [":icing_on_cake"] = "锦囊牌<br/>"..
  "<b>时机</b>：出牌阶段<br/>"..
  "<b>目标</b>：一名角色<br/>"..
  "<b>效果</b>：当目标角色下次获得牌后，其摸等量的牌（至多摸五张）。",

  ["icing_on_cake_skill"] = "锦上添花",
  ["#icing_on_cake_skill"] = "令一名角色下次获得牌后，其摸等量的牌",
  ["@icing_on_cake"] = "锦上添花",
}

local qingnang_book = fk.CreateCard{
  name = "qingnang_book",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  equip_skill = "#qingnang_book_skill",
  on_install = function(self, room, player)
    Treasure.onInstall(self, room, player)
    if self:getMark("qingnang_book_durability") == 0 then
      room:setCardMark(self, "qingnang_book_durability", 3)
    end
  end,
}
extension:addCardSpec("qingnang_book", Card.Heart, 9)
Fk:loadTranslationTable{
  ["qingnang_book"] = "青囊书",
  [":qingnang_book"] = "装备牌·宝物<br/>"..
  "<b>宝物技能</b>：锁定技，准备阶段，你加1点体力上限并回复1点体力（耐久度3，耐久度减至0时销毁）。",
}

local mobile_seal = fk.CreateCard{
  name = "mobile_seal",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeTreasure,
  equip_skill = "#mobile_seal_skill",
}
extension:addCardSpec("mobile_seal", Card.Spade, 13)
Fk:loadTranslationTable{
  ["mobile_seal"] = "传国玉玺",
  [":mobile_seal"] = "装备牌·宝物<br/>"..
  "<b>宝物技能</b>：锁定技，弃牌阶段开始时，你摸一张牌且手牌上限永久+2，然后若你不为主公，你失去1点体力。",
}

extension:loadCardSkels {
  hit_when_down,
  icing_on_cake,

  qingnang_book,
  mobile_seal,
}

return extension
