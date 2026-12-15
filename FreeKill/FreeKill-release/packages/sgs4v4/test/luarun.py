#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Minimal Lua 5.4 host built on the lua54.dll that ships with FreeKill.

There is no stand-alone Lua interpreter on a normal FreeKill install, but the
engine's own lua54.dll is a complete Lua 5.4.  This script loads it through
ctypes, registers the handful of C++ helpers the engine Lua expects
(directory listing etc.) and runs one Lua script with the FreeKill install
directory as the working directory.

Usage:  python luarun.py <script.lua> [args...]
"""
import ctypes
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FK_ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))

LUA_MULTRET = -1
CFUNC = ctypes.CFUNCTYPE(ctypes.c_int, ctypes.c_void_p)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    script = os.path.abspath(sys.argv[1])
    os.chdir(FK_ROOT)
    lua = ctypes.CDLL(os.path.join(FK_ROOT, "lua54.dll"))

    lua.luaL_newstate.restype = ctypes.c_void_p
    lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lua.luaL_loadfilex.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p]
    lua.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int,
                               ctypes.c_int, ctypes.c_ssize_t, ctypes.c_void_p]
    lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    lua.lua_tolstring.restype = ctypes.c_char_p
    lua.lua_pushstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.lua_pushstring.restype = ctypes.c_char_p
    lua.lua_pushboolean.argtypes = [ctypes.c_void_p, ctypes.c_int]
    lua.lua_pushinteger.argtypes = [ctypes.c_void_p, ctypes.c_longlong]
    lua.lua_createtable.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int]
    lua.lua_rawseti.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_longlong]
    lua.lua_pushcclosure.argtypes = [ctypes.c_void_p, CFUNC, ctypes.c_int]
    lua.lua_setglobal.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.lua_settop.argtypes = [ctypes.c_void_p, ctypes.c_int]
    lua.lua_toboolean.argtypes = [ctypes.c_void_p, ctypes.c_int]
    lua.lua_gettop.argtypes = [ctypes.c_void_p]

    L = lua.luaL_newstate()
    lua.luaL_openlibs(L)

    def arg_str(Ls, idx):
        s = lua.lua_tolstring(Ls, idx, None)
        return s.decode("utf-8") if s is not None else ""

    def host_ls(Ls):
        try:
            names = sorted(os.listdir(arg_str(Ls, 1) or "."))
        except OSError:
            names = []
        lua.lua_createtable(Ls, len(names), 0)
        for i, n in enumerate(names, 1):
            lua.lua_pushstring(Ls, n.encode("utf-8"))
            lua.lua_rawseti(Ls, -2, i)
        return 1

    def host_isdir(Ls):
        lua.lua_pushboolean(Ls, 1 if os.path.isdir(arg_str(Ls, 1)) else 0)
        return 1

    def host_exists(Ls):
        lua.lua_pushboolean(Ls, 1 if os.path.exists(arg_str(Ls, 1)) else 0)
        return 1

    def host_pwd(Ls):
        lua.lua_pushstring(Ls, os.getcwd().replace("\\", "/").encode("utf-8"))
        return 1

    def host_cd(Ls):
        os.chdir(arg_str(Ls, 1))
        return 0

    def host_write(Ls):
        # stdout writer that goes through Python (keeps ordering/encoding sane)
        s = lua.lua_tolstring(Ls, 1, None) or b""
        sys.stdout.buffer.write(s)
        return 0

    keep = []
    for name, fn in (("__host_ls", host_ls), ("__host_isdir", host_isdir),
                     ("__host_exists", host_exists), ("__host_pwd", host_pwd),
                     ("__host_cd", host_cd), ("__host_write", host_write)):
        cf = CFUNC(fn)
        keep.append(cf)
        lua.lua_pushcclosure(L, cf, 0)
        lua.lua_setglobal(L, name.encode())

    # script arguments -> global table __args
    lua.lua_createtable(L, 0, 0)
    for i, a in enumerate(sys.argv[2:], 1):
        lua.lua_pushstring(L, a.encode("utf-8"))
        lua.lua_rawseti(L, -2, i)
    lua.lua_setglobal(L, b"__args")

    rel = os.path.relpath(script, FK_ROOT).replace("\\", "/")
    rc = lua.luaL_loadfilex(L, rel.encode("utf-8"), None)
    if rc == 0:
        rc = lua.lua_pcallk(L, 0, LUA_MULTRET, 0, 0, None)
    ok = True
    if rc != 0:
        msg = lua.lua_tolstring(L, -1, None)
        sys.stdout.flush()
        print("LUA ERROR:", (msg or b"?").decode("utf-8", "replace"))
        ok = False
    elif lua.lua_gettop(L) > 0 and not lua.lua_toboolean(L, -1):
        ok = False  # script returned false -> failure
    sys.stdout.flush()
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
