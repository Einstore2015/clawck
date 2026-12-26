// Desktop stand-in for the firmware's viper module: compiles each source with gcc.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "lauxlib.h"
#include "lua.h"
#include "lualib.h"
typedef struct { size_t n; uint8_t d[]; } Buf;
#define B(L) ((Buf *)luaL_checkudata(L, 1, "vbuf"))
static int buf_new(lua_State *L) {
  size_t n = luaL_checkinteger(L, 1); Buf *b = lua_newuserdatauv(L, sizeof(Buf) + n + 8, 0);
  b->n = n; memset(b->d, 0, n); luaL_setmetatable(L, "vbuf"); return 1;
}
#define ACC(NAME, T) \
  static int get##NAME(lua_State *L) { Buf *b = B(L); lua_Integer i = luaL_checkinteger(L, 2); luaL_argcheck(L, i >= 0 && (i + 1) * sizeof(T) <= b->n, 2, "range"); lua_pushinteger(L, ((T *)b->d)[i]); return 1; } \
  static int set##NAME(lua_State *L) { Buf *b = B(L); lua_Integer i = luaL_checkinteger(L, 2); luaL_argcheck(L, i >= 0 && (i + 1) * sizeof(T) <= b->n, 2, "range"); ((T *)b->d)[i] = (T)luaL_checkinteger(L, 3); return 0; }
ACC(8, uint8_t) ACC(16, uint16_t) ACC(32, int32_t)
static int blen(lua_State *L) { lua_pushinteger(L, B(L)->n); return 1; }
static int tostr(lua_State *L) { Buf *b = B(L); size_t o = luaL_checkinteger(L, 2), n = luaL_checkinteger(L, 3); luaL_argcheck(L, o + n <= b->n, 3, "range"); lua_pushlstring(L, (char *)b->d + o, n); return 1; }
static int fromstr(lua_State *L) { Buf *b = B(L); size_t n; const char *s = luaL_checklstring(L, 2, &n); size_t o = luaL_optinteger(L, 3, 0); luaL_argcheck(L, o + n <= b->n, 2, "range"); memcpy(b->d + o, s, n); lua_settop(L, 1); return 1; }
typedef int32_t (*Fn)(int64_t, int64_t, int64_t, int64_t, int64_t, int64_t, int64_t, int64_t, int64_t, int64_t);
static int call(lua_State *L) {
  int64_t a[10] = {0}; int n = lua_gettop(L), want = lua_tointeger(L, lua_upvalueindex(2));
  if (n != want) return luaL_error(L, "viper: expected %d args, got %d", want, n);
  for (int i = 0; i < n; i++) {
    if (lua_isuserdata(L, i + 1)) a[i] = (int64_t)(intptr_t)((Buf *)luaL_checkudata(L, i + 1, "vbuf"))->d;
    else a[i] = luaL_checkinteger(L, i + 1);
  }
  Fn f = (Fn)lua_touserdata(L, lua_upvalueindex(1));
  lua_pushinteger(L, f(a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9])); return 1;
}
static int compile(lua_State *L) {
  static int seq; const char *src = luaL_checkstring(L, 1); char c[128], so[128], cmd[400];
  static const char *bad[] = {"?", "while", "break", "continue", "sizeof", "goto", "switch", NULL};
  for (int i = 0; bad[i]; i++) if (strstr(src, bad[i])) return luaL_error(L, "viper subset: '%s' not supported", bad[i]);
  snprintf(c, 128, "/tmp/cubic-sim-%d-%d.c", getpid(), ++seq); snprintf(so, 128, "/tmp/cubic-sim-%d-%d.so", getpid(), seq);
  FILE *f = fopen(c, "w"); fprintf(f, "#include <stdint.h>\n#include <stdbool.h>\n%s\n", src); fclose(f);
  snprintf(cmd, 400, "gcc -O1 -fno-strict-aliasing -shared -fPIC -o %s %s", so, c);
  if (system(cmd)) return luaL_error(L, "gcc failed");
  void *h = dlopen(so, RTLD_NOW); unlink(c); unlink(so);
  if (!h) return luaL_error(L, "%s", dlerror());
  void *fn = dlsym(h, "f"); int args = 1; const char *p = strchr(src, '('), *e = strchr(src, ')');
  for (; p < e; p++) if (*p == ',') args++;
  lua_pushlightuserdata(L, fn); lua_pushinteger(L, args); lua_pushcclosure(L, call, 2); return 1;
}
int main(int argc, char **argv) {
  lua_State *L = luaL_newstate(); luaL_openlibs(L);
  luaL_Reg m[] = {{"get8", get8}, {"set8", set8}, {"get16", get16}, {"set16", set16}, {"get32", get32}, {"set32", set32}, {"len", blen}, {"to_string", tostr}, {"from_string", fromstr}, {0, 0}};
  luaL_newmetatable(L, "vbuf"); luaL_newlib(L, m); lua_setfield(L, -2, "__index"); lua_pop(L, 1);
  luaL_Reg v[] = {{"buf", buf_new}, {"compile_c", compile}, {0, 0}}; luaL_newlib(L, v); lua_setglobal(L, "viper");
  lua_newtable(L); for (int i = 0; i < argc; i++) { lua_pushstring(L, argv[i]); lua_rawseti(L, -2, i); } lua_setglobal(L, "arg");
  if (luaL_loadfile(L, argv[1])) { fprintf(stderr, "%s\n", lua_tostring(L, -1)); return 1; }
  lua_getglobal(L, "debug"); lua_getfield(L, -1, "traceback"); lua_remove(L, -2); lua_insert(L, 1);
  if (lua_pcall(L, 0, 0, 1)) { fprintf(stderr, "%s\n", lua_tostring(L, -1)); return 1; }
  return 0;
}
