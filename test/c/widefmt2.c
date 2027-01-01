// ... and in a unit whose own typedef of the name is another type than the target's (1.6.170)
typedef int __darwin_wchar_t; typedef __darwin_wchar_t wchar_t;
int sprintf(char *, const char *, ...);
int main(void) {
  char b1[1], b4[4];
  sprintf(b1, "%3ls", L"ab");
  sprintf(b4, "%C%S", 65, L"x");
  return 0;
}
