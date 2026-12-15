-- 图鉴自制牌。全部登记为衍生牌（token）：不会自动进入任何牌堆，由技能或牌堆定义按名字取用。
-- 规则来源：用户提供的《三国杀身份场新概念介绍v5》。
local extension = Package:new("tujian_cards", Package.CardPack)
extension.extensionName = "tujian"

extension:loadSkillSkelsByPath("./packages/tujian/pkg/cards/skills")

Fk:loadTranslationTable{
  ["tujian_cards"] = "图鉴衍生牌",
}

-- 移花接木
local graft_flower = fk.CreateCard{
  name = "&graft_flower",
  type = Card.TypeTrick,
  skill = "graft_flower_skill",
}
extension:addCardSpec("graft_flower")
Fk:loadTranslationTable{
  ["graft_flower"] = "移花接木",
  [":graft_flower"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：一名有牌的其他角色<br/>"..
  "<b>效果</b>：目标角色选择一项：1.使用一张【杀】；2.交给你两张牌。",
  ["graft_flower_skill"] = "移花接木",
  ["#graft_flower_skill"] = "选择一名有牌的其他角色，其需使用一张【杀】，否则交给你两张牌",
}

-- 白衣渡江
local crossing_the_river_in_white = fk.CreateCard{
  name = "&crossing_the_river_in_white",
  type = Card.TypeTrick,
  skill = "crossing_the_river_in_white_skill",
}
extension:addCardSpec("crossing_the_river_in_white")
Fk:loadTranslationTable{
  ["crossing_the_river_in_white"] = "白衣渡江",
  [":crossing_the_river_in_white"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：一名角色<br/>"..
  "<b>效果</b>：你令目标角色将手牌摸至与手牌最多的角色相同，或令其将手牌弃置至与手牌最少的角色相同。",
  ["crossing_the_river_in_white_skill"] = "白衣渡江",
  ["#crossing_the_river_in_white_skill"] = "选择一名角色，令其将手牌摸至全场最多，或弃置至全场最少",
}

-- ===== 4v4 牌堆用的自制牌 =====
-- 这些牌不带花色点数登记（不自动进任何牌堆），由牌堆定义按名字取用；名字见各 fk.CreateCard。

-- 毒是第四种属性（用户 2026-12-12 裁定）：和火、雷、冰一样是属性伤害，可以铁索传导
fk.TjPoisonDamage = "tj_poison_damage"
Fk:addDamageNature(fk.TjPoisonDamage, "tj_poison_damage")
Fk:loadTranslationTable{ ["tj_poison_damage"] = "毒" }

local tj_poison__slash = fk.CreateCard{
  name = "&tj_poison__slash",
  type = Card.TypeBasic,
  skill = "tj_poison__slash_skill",
  is_damage_card = true,
  damage_type = fk.TjPoisonDamage,
}
extension:addCardSpec("tj_poison__slash")
Fk:loadTranslationTable{
  ["tj_poison__slash"] = "毒杀",
  [":tj_poison__slash"] = "基本牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：攻击范围内的一名角色<br/>"..
  "<b>效果</b>：对目标角色造成1点伤害。当你使用毒【杀】造成伤害时，你可以防止此伤害，改为令其失去等量体力。",
  ["tj_poison__slash_skill"] = "毒杀",
}

local jishen_bow = fk.CreateCard{
  name = "&jishen_bow",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 5,
  equip_skill = "#jishen_bow_skill",
}
extension:addCardSpec("jishen_bow", Card.Heart, 5)
Fk:loadTranslationTable{
  ["jishen_bow"] = "姬神弓",
  [":jishen_bow"] = "装备牌·武器<br/><b>攻击范围</b>：5<br/>"..
  "<b>武器技能</b>：当你使用【杀】对目标角色造成伤害时，你可以获得其装备区里的一张牌。",
}

-- 方天画戟（图鉴覆盖版）：用户 2026-12-14 的新规则。标准包的 halberd 不动，4v4 牌堆改用这张。
local tj__halberd = fk.CreateCard{
  name = "&tj__halberd",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeWeapon,
  attack_range = 4,
  equip_skill = "#tj__halberd_skill",
}
extension:addCardSpec("tj__halberd", Card.Diamond, 12)
Fk:loadTranslationTable{
  ["tj__halberd"] = "方天画戟",
  [":tj__halberd"] = "装备牌·武器<br/><b>攻击范围</b>：4<br/>"..
  "<b>武器技能</b>：①当你使用的【杀】是你最后一张手牌时，你可以为此【杀】额外指定两个目标。"..
  "②当你使用【杀】指定一个目标后，你可以弃置一张【杀】，为此【杀】额外指定两个目标。",
}

-- 护心镜（图鉴覆盖版）：规则同应变篇；修了「有时候不触发」（见 skills/tj__breastplate.lua 开头）。
local tj__breastplate = fk.CreateCard{
  name = "&tj__breastplate",
  type = Card.TypeEquip,
  sub_type = Card.SubtypeArmor,
  equip_skill = "#tj__breastplate_skill",
  special_skills = { "#put_equip" },
}
extension:addCardSpec("tj__breastplate", Card.Club, 1)
Fk:loadTranslationTable{
  ["tj__breastplate"] = "护心镜",
  [":tj__breastplate"] = "装备牌·防具<br/>"..
  "<b>防具技能</b>：当你受到大于1点的伤害或致命伤害时，你可以将装备区里的【护心镜】置入弃牌堆，防止此伤害。"..
  "出牌阶段，你可以将手牌中的【护心镜】置入其他角色的装备区。",
}

local bean_soldiers = fk.CreateCard{
  name = "&bean_soldiers",
  type = Card.TypeTrick,
  skill = "bean_soldiers_skill",
}
extension:addCardSpec("bean_soldiers")
Fk:loadTranslationTable{
  ["bean_soldiers"] = "撒豆成兵",
  [":bean_soldiers"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：你<br/>"..
  "<b>效果</b>：若你的势力为神，你摸X张牌；否则你将手牌摸至X张（X为你的体力上限且最多为5）。",
  ["bean_soldiers_skill"] = "撒豆成兵",
  ["#bean_soldiers_skill"] = "对你使用：神势力摸X张牌，否则将手牌摸至X张（X为体力上限，至多5）",
}

local self_restraint = fk.CreateCard{
  name = "&self_restraint",
  type = Card.TypeTrick,
  skill = "self_restraint_skill",
}
extension:addCardSpec("self_restraint")
Fk:loadTranslationTable{
  ["self_restraint"] = "故步自封",
  [":self_restraint"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：一名其他角色<br/>"..
  "<b>效果</b>：目标角色的随机一个技能失效，直到该角色的下回合结束。",
  ["self_restraint_skill"] = "故步自封",
  ["#self_restraint_skill"] = "选择一名其他角色，其随机一个技能失效直到其下回合结束",
}

local add_fuel = fk.CreateCard{
  name = "&add_fuel",
  type = Card.TypeTrick,
  skill = "add_fuel_skill",
  multiple_targets = true,
}
extension:addCardSpec("add_fuel")
Fk:loadTranslationTable{
  ["add_fuel"] = "火上浇油",
  [":add_fuel"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：所有角色<br/>"..
  "<b>效果</b>：目标角色依次展示手牌中所有的伤害牌，这些牌造成的伤害+1。",
  ["add_fuel_skill"] = "火上浇油",
  ["#add_fuel_skill"] = "所有角色展示手牌中的伤害牌，这些牌造成的伤害+1",
}

local burning_camp = fk.CreateCard{
  name = "&burning_camp",
  type = Card.TypeTrick,
  skill = "burning_camp_skill",
  is_damage_card = true,
  damage_type = fk.FireDamage,
}
extension:addCardSpec("burning_camp")
Fk:loadTranslationTable{
  ["burning_camp"] = "绽火燎营",
  [":burning_camp"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：一名有牌的角色<br/>"..
  "<b>效果</b>：你展示目标角色的一张牌，然后你可以弃置一张与展示的牌花色相同的手牌。若如此做，你弃置被展示的牌并对其造成1点火焰伤害，"..
  "若其受到此伤害时已横置，此牌结算结束后，你获得之。",
  ["burning_camp_skill"] = "绽火燎营",
  ["#burning_camp_skill"] = "选择一名有牌的角色，展示其一张牌，可弃置同花色手牌对其造成1点火焰伤害",
}

local tj__drowning = fk.CreateCard{
  name = "&tj__drowning",
  type = Card.TypeTrick,
  skill = "tj__drowning_skill",
  is_damage_card = true,
  damage_type = fk.ThunderDamage,
}
extension:addCardSpec("tj__drowning")
Fk:loadTranslationTable{
  ["tj__drowning"] = "水淹七军",
  [":tj__drowning"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：至多两名角色<br/>"..
  "<b>效果</b>：第一名目标角色受到1点雷电伤害并弃置一张牌，其余目标角色受到1点雷电伤害并摸一张牌。",
  ["tj__drowning_skill"] = "水淹七军",
  ["#tj__drowning_skill"] = "选择至多两名角色：第一名受到1点雷电伤害并弃一张牌，第二名受到1点雷电伤害并摸一张牌",
}

local tj__lure_tiger = fk.CreateCard{
  name = "&tj__lure_tiger",
  type = Card.TypeTrick,
  skill = "tj__lure_tiger_skill",
}
extension:addCardSpec("tj__lure_tiger")
Fk:loadTranslationTable{
  ["tj__lure_tiger"] = "调虎离山",
  [":tj__lure_tiger"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：一至两名其他角色<br/>"..
  "<b>效果</b>：目标角色被移出游戏，不参与除胜利结算外的所有其他结算直到回合结束。你摸一张牌。",
  ["tj__lure_tiger_skill"] = "调虎离山",
  ["#tj__lure_tiger_skill"] = "选择一至两名其他角色，将其移出游戏直到回合结束，你摸一张牌",
}

local tj__alliance_feast = fk.CreateCard{
  name = "&tj__alliance_feast",
  type = Card.TypeTrick,
  skill = "tj__alliance_feast_skill",
  multiple_targets = true,
}
extension:addCardSpec("tj__alliance_feast")
Fk:loadTranslationTable{
  ["tj__alliance_feast"] = "联军盛宴",
  [":tj__alliance_feast"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：你和一个其他势力的所有角色<br/>"..
  "<b>效果</b>：你选择一项：1.回复X点体力；2.摸X张牌（X为该势力存活角色数）。然后该势力的每名目标角色各摸一张牌且重置其武将牌。",
  ["tj__alliance_feast_skill"] = "联军盛宴",
  ["#tj__alliance_feast_skill"] = "选择一名其他势力的角色（代表其势力），你回复体力或摸牌，该势力角色各摸一张牌并重置",
}

local xihan_treasure = fk.CreateCard{
  name = "&xihan_treasure",
  type = Card.TypeBasic,
  skill = "tj_joker_skill",
  is_passive = true,
}
extension:addCardSpec("xihan_treasure")
Fk:loadTranslationTable{
  ["xihan_treasure"] = "西汉秘宝",
  [":xihan_treasure"] = "小王<br/><b>效果</b>：可以当牌堆中有的任意基本牌使用或打出。<br/>"..
  "在牌堆和弃牌堆里无花色，进入角色区域时随机视为♠或♣。作为判定牌翻出时须重新判定。拼点时大于所有普通点数牌，仅小于【古筝雷鬼】。",
  ["tj_joker_skill"] = "王牌",
}

local guzheng_thunder = fk.CreateCard{
  name = "&guzheng_thunder",
  type = Card.TypeBasic,
  skill = "tj_joker_skill",
  is_passive = true,
}
extension:addCardSpec("guzheng_thunder")
Fk:loadTranslationTable{
  ["guzheng_thunder"] = "古筝雷鬼",
  [":guzheng_thunder"] = "大王<br/><b>效果</b>：可以当牌堆中有的任意基本牌或锦囊牌（含延时锦囊）使用（基本牌亦可打出）。<br/>"..
  "在牌堆和弃牌堆里无花色，进入角色区域时随机视为<font color='red'>♥</font>或<font color='red'>♦</font>。作为判定牌翻出时须重新判定。拼点时大于所有牌。",
}

-- 舌战群儒
local tj__debate = fk.CreateCard{
  name = "&tj__debate",
  type = Card.TypeTrick,
  skill = "tj__debate_skill",
  is_damage_card = true,
  multiple_targets = true,
}
extension:addCardSpec("tj__debate")
Fk:loadTranslationTable{
  ["tj__debate"] = "舌战群儒",
  [":tj__debate"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：除你以外的所有角色<br/>"..
  "<b>效果</b>：你展示一张手牌，目标角色需依次展示一张与所展示牌相同花色的手牌，否则该角色受到1点伤害。",
  ["tj__debate_skill"] = "舌战群儒",
  ["#tj__debate_skill"] = "对所有其他角色使用：你展示一张手牌，其他角色需展示相同花色的手牌，否则受到1点伤害",
}

-- 偷梁换柱（用户版本）
local tj__replace_fake = fk.CreateCard{
  name = "&tj__replace_fake",
  type = Card.TypeTrick,
  skill = "tj__replace_fake_skill",
}
extension:addCardSpec("tj__replace_fake")
Fk:loadTranslationTable{
  ["tj__replace_fake"] = "偷梁换柱",
  [":tj__replace_fake"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：一名装备区牌数大于你的角色<br/>"..
  "<b>效果</b>：其将装备区里的X张牌置入你的装备区（X为你与其装备区牌数之差的一半，向上取整）。",
  ["tj__replace_fake_skill"] = "偷梁换柱",
  ["#tj__replace_fake_skill"] = "选择一名装备区牌数大于你的角色，其将装备区里的牌置入你的装备区",
}

-- 落井下石（不在牌堆里，衍生牌）
local tj__stone = fk.CreateCard{
  name = "&tj__stone",
  type = Card.TypeTrick,
  skill = "tj__stone_skill",
  is_damage_card = true,
  multiple_targets = true,
}
extension:addCardSpec("tj__stone")
Fk:loadTranslationTable{
  ["tj__stone"] = "落井下石",
  [":tj__stone"] = "锦囊牌<br/><b>时机</b>：出牌阶段<br/><b>目标</b>：所有其他已受伤的角色<br/>"..
  "<b>效果</b>：你对目标角色各造成1点伤害。",
  ["tj__stone_skill"] = "落井下石",
  ["#tj__stone_skill"] = "对所有其他已受伤的角色各造成1点伤害",
}

-- ===== 空白装备：用于把非装备牌「置入装备区」（贺齐·戎甲等），本身没有任何效果 =====
local blanks = {}
for _, spec in ipairs{
  { "weapon", Card.SubtypeWeapon }, { "armor", Card.SubtypeArmor },
  { "offensive_horse", Card.SubtypeOffensiveRide }, { "defensive_horse", Card.SubtypeDefensiveRide },
  { "treasure", Card.SubtypeTreasure },
} do
  local name = spec[1] .. "__tj_blank"
  table.insert(blanks, fk.CreateCard{
    name = "&" .. name,
    type = Card.TypeEquip,
    sub_type = spec[2],
  })
  extension:addCardSpec(name)
  Fk:loadTranslationTable{
    [name] = "置入牌",
    [":" .. name] = "因技能效果置入装备区的非装备牌。占用一个装备栏，没有装备效果。",
  }
end
extension:loadCardSkels(blanks)

extension:loadCardSkels {
  graft_flower,
  crossing_the_river_in_white,
  tj_poison__slash,
  jishen_bow,
  tj__halberd,
  tj__breastplate,
  bean_soldiers,
  self_restraint,
  add_fuel,
  burning_camp,
  tj__drowning,
  tj__lure_tiger,
  tj__alliance_feast,
  xihan_treasure,
  guzheng_thunder,
  tj__debate,
  tj__replace_fake,
  tj__stone,
}

return extension
