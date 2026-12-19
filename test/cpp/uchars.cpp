// C++'S UNICODE CHARACTER TYPES MIXED (1.6.182; clang 23's -Wcharacter-conversion): arithmetic, bitwise operations, comparisons,
// conditionals and compound assignments of two of char8_t, char16_t and char32_t, and an implicit conversion of one to another at
// each site; a constant that is one code unit of one code point in both types compares with no word; a shift, a logical operator
// and a cast say nothing
int a(char16_t x, char32_t y) { return x + y; }
bool b(char16_t x, char32_t y) { return x == y; }
char16_t c(char32_t y) { return y; }
char8_t d(char16_t y) { return y; }
int e(char8_t x, char16_t y) { return x < y; }
char32_t f(char16_t y) { return y; }
int g(wchar_t w, char16_t y) { return w + y; }
char16_t a1(char8_t x) { return x; }
char32_t a2(char8_t x) { return x; }
char8_t a3(char32_t x) { return x; }
char16_t a4() { return U'x'; }
char16_t a5() { return U'\x10000'; }
void a6(char16_t &r, char32_t y) { r = y; r += y; }
int a7(char16_t x, char32_t y) { return x - y + (x * y) + (x & y); }
bool a8(char8_t x, char32_t y) { return x != y || x <= y; }
char16_t a9(char32_t y) { return (char16_t)y; }
char16_t a11(char32_t y) { char16_t c = y; char16_t d{static_cast<char16_t>(y)}; return c + d; }
void a12(char16_t); void a13(char32_t y) { a12(y); }
int b1(char16_t x, char32_t y) { return (x << y) + (x >> 1); }
int b2(char16_t x) { return x + U'a'; }
int b3(char16_t x) { return x == U'a'; }
int b5(char16_t x, char32_t y) { return x && y; }
int b6(char16_t x, char32_t y) { return x ? y : x; }
int b7(char8_t x, char16_t y) { return x | y; }
int c1(char16_t x) { return x == U'\x10000'; }
int c2(char16_t x) { return x == U'\x80'; }
int c3(char16_t x) { return x == U'\xd800'; }
int c4(char8_t x) { return x == u'\x80'; }
int c5(char8_t x) { return x == u'\x7f'; }
int c6(char16_t x) { return x + U'\x10000'; }
int c7(char32_t y) { return u'a' + y; }
int c8(char32_t y) { return y ? u'a' : y; }
int c9(char16_t x, char32_t y) { return (x / y) + (x % y) + (x ^ y) + (x | y); }
char16_t e1(void) { return u8'\x80'; }
char32_t e2(void) { return u8'\xff'; }
char16_t e3(void) { char16_t x = u8'a'; return x; }
char8_t e4(void) { return u'\x80'; }
char16_t e5(void) { return U'\xd800'; }
char8_t e6(void) { return U'\xe9'; }
