#include <uchar.h>
#include <stdio.h>
#include <wchar.h>
char16_t g16[] = u"h\u00e9\U0001F600"; char32_t g32[] = U"h\U0001F600"; const char16_t *p16 = u"abc"; const char32_t *p32 = U"ab" U"c";
static int len16(const char16_t *s) { int n = 0; while (s[n]) n++; return n; }
int main(void) {
  char16_t c = u'x'; char32_t d = U'\U0001F600'; char e = U'\U0001F600'; short s = u'\uFFFF'; unsigned short us = u'\uFFFF'; char16_t f = U'\U0001F600'; int i = u'a' + 1; (void)e;
  printf("%zu %zu %d %d\n", sizeof g16, sizeof g32, len16(p16), len16(u"\U0001F600z"));
  printf("%zu %zu %zu %zu\n", sizeof u"ab", sizeof U"ab", sizeof u'a', sizeof U'a');
  printf("%d %u %d %d %d %d\n", c, d, s, us, f, i);
  printf("%d %d\n", _Generic(u"a"[0], char16_t: 1, default: 2), _Generic(+u'a', int: 1, default: 2));
  printf("%x %x\n", (unsigned)p32[2], (unsigned)g32[1]);
  switch (d) { case U'\U0001F600': puts("face"); break; default: puts("none"); }
  if (u'\xffff' > 0 && U'\xffffffff' > 0) puts("unsigned");
  printf("%ls %d\n", L"w", L'a' == U'a');
  return 0;
}
