// A DIRECT CALL OF THE LIBRARY'S __memcpy_chk AND __sprintf_chk IN C++, for the driver gate (1.6.167): no builtin's -- clang++
// says no size's word and no format's of it --, beside the builtins' own calls, which say theirs
extern "C" { void *__memcpy_chk(void *, const void *, unsigned long, unsigned long); int __sprintf_chk(char *, int, unsigned long, const char *, ...); }
void f(const char *s) {
  char b[8];
  __memcpy_chk(b, s, 20, 8);
  __builtin___memcpy_chk(b, s, 20, 8);
  __memcpy_chk(b, s, sizeof s, 8);
  __sprintf_chk(b, 0, 4, "%s", 5);
  __builtin___sprintf_chk(b, 0, 4, "%s", 5);
  __memcpy_chk(b, s, 20, 8); __builtin___memcpy_chk(b, s, 20, 8);
}
