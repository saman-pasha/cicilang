/* SIZEOF A STRING LITERAL OVER AN ELEMENT'S SIZE (1.6.182): a literal is an array, no named pointer, and says no word of
   -Wsizeof-pointer-div or -Wsizeof-array-div; a named pointer beside it says clang's */
int f(void) { return (int)(sizeof(L"ab") / sizeof(L'a')); }
int g(void) { return sizeof(L"ab") / sizeof(L'a') + sizeof(U"ab") / sizeof(U'a'); }
int h(void) { return sizeof("ab") / sizeof('a') + sizeof(u8"ab") / sizeof(char); }
int k(void) { return sizeof(u"ab") / sizeof(u'a') + sizeof(L"ab") / sizeof(short); }
int m(const int *p) { return sizeof(p) / sizeof(*p); }
