#define S(...) #__VA_ARGS__
#define XS(...) S(__VA_ARGS__)
#define LIT "\x41\101\n" '\4'
int puts(const char *);
int main(void) {
  puts(S("\""));
  puts(S('é'));
  puts(S("\x41" "\101" '\4' '\'' "\u00e9" "é" "\\" "\""));
  puts(S(L"\x41" u"\x42" U'\U0001F600' u8"\x43" 'ab' L'\0'));
  puts(S(café "café" 'é'));
  puts(XS(LIT));
  puts(XS(S(LIT)));
  puts(S(a "b" 'c' "d\\"));
  puts("\q" S("\""));
  return 0;
}
