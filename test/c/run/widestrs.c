/* WIDE STRINGS' ESCAPES (1.6.182): an escape in L"...", u"..." and U"..." is one element of its value -- a hex past 0xff, an
   octal past 0377, a value past 2^21 and past 2^31 among them --, where the native lexer put its low eight bits; a wide
   character past a signed wchar_t's range is the wchar_t's; and a string literal's element at a constant index is a constant
   of a global, an enumerator, a case's label and a static assertion */
#include <stdio.h>
#define WIDE(s) L ## s
#define U16(s) u ## s
enum { E1 = "ab"[1], E2 = L"\x1234"[0], E3 = u"xyz"[3] };
_Static_assert("ab"[1] == 'b' && U"\x10ffff"[0] == 0x10ffff, "a literal's element");
int g1 = "ab"[1], g2 = L"\xff"[0], g3 = u"\xd800\xdbff"[1], g4 = "\xff"[0] < 0, g5 = L"\xffffffff"[0] > 0;
long long g6 = L'\x80000000', g7 = U'\xffffffff', g8 = L"a\x10000000"[1], g9 = u"\U00010000"[1];
static int kind(int c) { switch (c) { case "ab"[0]: return 1; case L"\x100"[0]: return 2; default: return 0; } }
int main(void) {
  printf("%x %x %x %x\n", (unsigned)L"\x7fffffff"[0], (unsigned)L"\x10ffff"[0], (unsigned)L"\xffff"[0], (unsigned)L"a\x1234z"[1]);
  printf("%x %x %x %x\n", (unsigned)L'\x7fffffff', (unsigned)L'\x10ffff', (unsigned)u"\xffff"[0], (unsigned)U"\x10ffff"[0]);
  printf("%x %x %x %x\n", (unsigned)L"\777"[0], (unsigned)L"\u20ac"[0], (unsigned)L"\x80-"[0], (unsigned)L"\x7fffffff\x10000000"[1]);
  printf("%d %d %d %d %d %d\n", L'\xffffffff' > 0, L"\xffffffff"[0] > 0, (int)(sizeof(L"\x7fffffff\x10ffff") / sizeof(L'a')), (int)sizeof(U"\x10ffff" "a") + (int)sizeof(u"\U0010ffff" "a"), E1, E2);
  printf("%d %d %d %d %d %d %lld %lld %lld %d %d %d\n", E3, g1, g2, g3, g4, g5, g6, g7, g8, kind('a'), kind(0x100), kind(7));
  printf("%lld %x %x %x %x\n", g9, (unsigned)WIDE("\x1234")[0], (unsigned)WIDE("a\x7fffffff")[1], (unsigned)U16("\xd7ff\U00010001")[2], (unsigned)WIDE("\xffffffff")[0]);
  return 0;
}
