-- Select once per script load so cached teller labels and phone text use the same language.
-- 1.0.2.1: GET_CURRENT_LANGUAGE returns the game's 32-bit locale key.
-- The engine hashes the lowercase locale tag and can fall back to its base tag.
local variants = {
    en = {"en", "en-us", "en-gb"},
    fr = {"fr", "fr-fr", "fr-ca"},
    de = {"de", "de-de"},
    it = {"it", "it-it"},
    ["es-ES"] = {"es", "es-es"},
    ["es-MX"] = {"es-mx", "es-419", "es-la", "es-us", "es-ar", "es-cl", "es-co"},
    ["pt-BR"] = {"pt", "pt-br"},
    ["pt-PT"] = {"pt-pt"},
    pl = {"pl", "pl-pl"},
    ru = {"ru", "ru-ru"},
    ko = {"ko", "ko-kr"},
    ja = {"ja", "ja-jp"},
    ["zh-CN"] = {"zh", "zh-cn", "zh-sg", "zh-hans"},
    ["zh-TW"] = {"zh-tw", "zh-hk", "zh-mo", "zh-hant"},
}

local function localeHash(tag)
    local hash = 0
    for i = 1, #tag do
        hash = bit32.band(hash + string.byte(tag, i), 0xFFFFFFFF)
        hash = bit32.band(hash + bit32.lshift(hash, 10), 0xFFFFFFFF)
        hash = bit32.bxor(hash, bit32.rshift(hash, 6))
    end
    hash = bit32.band(hash + bit32.lshift(hash, 3), 0xFFFFFFFF)
    hash = bit32.bxor(hash, bit32.rshift(hash, 11))
    return bit32.band(hash + bit32.lshift(hash, 15), 0xFFFFFFFF)
end

local byHash = {}
for tag, aliases in variants do
    for _, alias in aliases do byHash[localeHash(alias)] = tag end
end


local ok, key = pcall(function()
    return vise.native.call("LOCALIZATION::GET_CURRENT_LANGUAGE", "->u32")
end)
local tag = if ok and type(key) == "number" then byHash[bit32.band(key, 0xFFFFFFFF)] else nil
local messages: {[string]: string} = {}
if tag and tag ~= "en" then
    local loaded, data = pcall(require, "leonida_lang_" .. tag:gsub("-", "_"))
    if loaded and type(data) == "table" then messages = data end
end

-- Numbered fields let translations move the amount or character name.
return function(english: string, ...: any): string
    local text = messages[english] or english
    if select("#", ...) == 0 then return text end
    local values = {...}
    return (text:gsub("{(%d+)}", function(index)
        return tostring(values[tonumber(index)])
    end))
end
