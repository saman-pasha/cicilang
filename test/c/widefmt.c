// a wide literal for a wide format in a unit that declares no wchar_t (1.6.170): the target's own wide type, clang's

int sprintf(char *, const char *, ...);
int main(void) {
  char b1[1], b4[4];
  sprintf(b1, "%3ls", L"ab");
  sprintf(b4, "%C%S", 65, L"x");
  return 0;
}
