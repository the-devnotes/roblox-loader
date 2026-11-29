// ClipperHub Lua payload encoder.
// Emits a self-contained Lua file: custom-base64 + reversible transforms + RC4 + checksum,
// ending with loadstring(code). Output is plain Lua, so it runs on Roblox executors.
//
// Build:  g++ -O2 -std=c++17 -o tools/encode_lua tools/encode_lua.cpp
// Usage:  tools/encode_lua <plain.lua> <encoded.lua>

#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <iterator>
#include <random>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

using Bytes = std::vector<uint8_t>;

static Bytes readFile(const std::string& path)
{
    std::ifstream f(path, std::ios::binary);
    if (!f) throw std::runtime_error("cannot open " + path);
    return Bytes(std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>());
}

static void writeFile(const std::string& path, const std::string& text)
{
    std::ofstream f(path, std::ios::binary | std::ios::trunc);
    if (!f) throw std::runtime_error("cannot write " + path);
    f.write(text.data(), static_cast<std::streamsize>(text.size()));
}

static uint32_t checksum(const Bytes& bytes)
{
    uint32_t sum = 0;
    for (uint8_t c : bytes) sum = (sum * 31u + c) % 1000003u;
    return sum;
}

static std::string luaCharList(const std::string& text)
{
    std::ostringstream out;
    out << "string.char(";
    for (size_t i = 0; i < text.size(); ++i)
    {
        if (i) out << ',';
        out << static_cast<int>(static_cast<unsigned char>(text[i]));
    }
    out << ')';
    return out.str();
}

static Bytes rc4Stream(const std::string& key, size_t length)
{
    std::array<uint8_t, 256> box{};
    for (int i = 0; i < 256; ++i) box[i] = static_cast<uint8_t>(i);

    int j = 0;
    for (int i = 0; i < 256; ++i)
    {
        j = (j + box[i] + static_cast<unsigned char>(key[static_cast<size_t>(i) % key.size()])) & 255;
        std::swap(box[i], box[j]);
    }

    Bytes out(length);
    int ri = 0, rj = 0;
    for (size_t k = 0; k < length; ++k)
    {
        ri = (ri + 1) & 255;
        rj = (rj + box[ri]) & 255;
        std::swap(box[ri], box[rj]);
        out[k] = box[(box[ri] + box[rj]) & 255];
    }
    return out;
}

static std::string base64(const Bytes& bytes, const std::string& alphabet)
{
    std::string out;
    out.reserve(((bytes.size() + 2) / 3) * 4);
    for (size_t i = 0; i < bytes.size(); i += 3)
    {
        uint32_t v = static_cast<uint32_t>(bytes[i]) << 16;
        const bool hasSecond = i + 1 < bytes.size();
        const bool hasThird = i + 2 < bytes.size();
        if (hasSecond) v |= static_cast<uint32_t>(bytes[i + 1]) << 8;
        if (hasThird) v |= bytes[i + 2];

        out += alphabet[(v >> 18) & 63];
        out += alphabet[(v >> 12) & 63];
        out += hasSecond ? alphabet[(v >> 6) & 63] : '=';
        out += hasThird ? alphabet[v & 63] : '=';
    }
    return out;
}

int main(int argc, char** argv)
{
    if (argc != 3)
    {
        std::cerr << "usage: encode_lua <plain.lua> <encoded.lua>\n";
        return 1;
    }

    try
    {
        const Bytes src = readFile(argv[1]);
        const size_t n = src.size();

        // Deterministic per source: same plain input always yields the same payload.
        std::mt19937 rng(checksum(src) ^ static_cast<uint32_t>(n * 2654435761u));

        // No '"', '\\', whitespace or '=' -> safe inside a Lua string literal; '=' is padding.
        std::string charset =
            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
            "!?@#$%^&*()_+-[]{};:,./~";
        std::shuffle(charset.begin(), charset.end(), rng);
        const std::string alphabet = charset.substr(0, 64);

        std::string key;
        for (int i = 0; i < 16; ++i) key += charset[rng() % charset.size()];

        const std::string a = "ClipperHub-VM-v2-2026";
        const std::string b = "lang-vm-clipper-2026";

        // src -> RC4 -> reversible byte transforms -> custom base64
        const Bytes stream = rc4Stream(key, n);
        Bytes target(n), mid(n), mixed(n);
        for (size_t i = 0; i < n; ++i) target[i] = src[i] ^ stream[i];
        for (size_t i = 0; i < n; ++i)
        {
            const uint8_t v = target[i] ^ static_cast<uint8_t>(a[i % a.size()]);
            mid[i] = static_cast<uint8_t>((v + (i % 251) + 23) & 255);
        }
        for (size_t i = 0; i < n; ++i)
        {
            const uint8_t v = static_cast<uint8_t>((mid[n - 1 - i] + static_cast<uint8_t>(b[i % b.size()])) & 255);
            mixed[i] = static_cast<uint8_t>(v ^ ((i * 7) & 255));
        }
        const std::string payload = base64(mixed, alphabet);

        std::ostringstream out;
        out << "-- ClipperHub VM-encoded payload | generator: tools/encode_lua.cpp\n"
            << "local _a = " << luaCharList(a) << "\n"
            << "local _b = " << luaCharList(b) << "\n"
            << "local _key = " << luaCharList(key) << "\n"
            << "local _c = \"" << alphabet << "\"\n"
            << "local _d = " << checksum(src) << "\n"
            << "local _e = table.concat({\n";
        for (size_t i = 0; i < payload.size(); i += 120)
            out << '"' << payload.substr(i, 120) << "\",\n";
        out << "})\n\n";

        out << R"LUA(local _f = {}
for _i = 1, #_c do _f[_c:sub(_i, _i)] = _i - 1 end

local _g, _h = {}, 1
local _p = 1
while _p <= #_e do
	local _x = _f[_e:sub(_p, _p)]
	local _y = _f[_e:sub(_p + 1, _p + 1)]
	local _s = _e:sub(_p + 2, _p + 2)
	local _t = _e:sub(_p + 3, _p + 3)
	_g[_h] = _x * 4 + math.floor(_y / 16)
	_h = _h + 1
	if _s ~= "=" then
		local _z = _f[_s]
		_g[_h] = (_y % 16) * 16 + math.floor(_z / 4)
		_h = _h + 1
		if _t ~= "=" then
			_g[_h] = (_z % 4) * 64 + _f[_t]
			_h = _h + 1
		end
	end
	_p = _p + 4
end

local _xor = bit32 and bit32.bxor or function(u, v)
	local r, bit = 0, 1
	for _ = 1, 8 do
		if (u % 2) ~= (v % 2) then r = r + bit end
		u = math.floor(u / 2)
		v = math.floor(v / 2)
		bit = bit * 2
	end
	return r
end

local _m, _n, _bl, _al = {}, #_g, #_b, #_a
for _i = 1, _n do
	local _v = _xor(_g[_i], ((_i - 1) * 7) % 256)
	_v = (_v - string.byte(_b, ((_i - 1) % _bl) + 1)) % 256
	_m[_n - _i + 1] = _v
end

local _stage = {}
for _i = 1, _n do
	local _v = (_m[_i] - ((_i - 1) % 251) - 23) % 256
	_stage[_i] = string.char(_xor(_v, string.byte(_a, ((_i - 1) % _al) + 1)))
end
local _stream = table.concat(_stage)

local _box = {}
for _i = 0, 255 do _box[_i] = _i end
local _j = 0
for _i = 0, 255 do
	_j = (_j + _box[_i] + string.byte(_key, (_i % #_key) + 1)) % 256
	_box[_i], _box[_j] = _box[_j], _box[_i]
end
local _ri, _rj, _out = 0, 0, {}
for _i = 1, #_stream do
	_ri = (_ri + 1) % 256
	_rj = (_rj + _box[_ri]) % 256
	_box[_ri], _box[_rj] = _box[_rj], _box[_ri]
	_out[_i] = string.char(_xor(_stream:byte(_i), _box[(_box[_ri] + _box[_rj]) % 256]))
end
local _code = table.concat(_out)

local _sum = 0
for _i = 1, #_code do _sum = (_sum * 31 + _code:byte(_i)) % 1000003 end
if _sum ~= _d then error("[ClipperHub] payload checksum mismatch") end

local _load = loadstring or load
local _run = _load and _load(_code)
if not _run then error("[ClipperHub] payload decode failed") end
return _run()
)LUA";

        writeFile(argv[2], out.str());
        std::cout << "encoded " << n << " bytes -> " << argv[2] << '\n';
    }
    catch (const std::exception& e)
    {
        std::cerr << "error: " << e.what() << '\n';
        return 1;
    }
    return 0;
}
