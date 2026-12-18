/* clang's _chk builtins called by name, for the driver gate (1.6.167): the words name the library's function, and the size
   rule the builtin as written */
char g[4];
int printf(const char *, ...);
void f(const char *s, int n) {
  char b[4];
  __builtin___strcpy_chk(b, "too long for it", __builtin_object_size(b, 1));
  __builtin___memcpy_chk(b, s, 8, __builtin_object_size(b, 0));
  __builtin___memset_chk(b, 0, 9, __builtin_object_size(b, 0));
  __builtin___strncpy_chk(b, s, 10, __builtin_object_size(b, 1));
  __builtin___sprintf_chk(b, 0, __builtin_object_size(b, 1), "%d %s", n, "abcdef");
  __builtin___snprintf_chk(b, 10, 0, __builtin_object_size(b, 1), "%d", n);
  __builtin___sprintf_chk(b, 0, __builtin_object_size(b, 1), "%d %d");
  __builtin___memcpy_chk(b, s, sizeof s, __builtin_object_size(b, 0));
  __builtin___strcat_chk(b, "abcdefgh", __builtin_object_size(b, 1));
  __builtin___memmove_chk(b, s, 8, __builtin_object_size(b, 0));
  __builtin___stpcpy_chk(b, "abcdefgh", __builtin_object_size(b, 1));
  __builtin___memcpy_chk(b, s, 8, 4);
  __builtin___memcpy_chk(b, s, 8, 16);
  __builtin___memcpy_chk(g, s, 8, n);
  __builtin___snprintf_chk(b, 3, 0, 2, "%d", n);
  __builtin___sprintf_chk(b, 0, 4, "%s", 5);
  __builtin___vsprintf_chk(b, 0, 4, "%d %d", 0);
}
