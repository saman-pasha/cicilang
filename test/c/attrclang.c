// a scope that is the predefined macro `__clang__' (1.6.169): clang's word of the macro with its note in the macro's own buffer,
// then the unknown name's with the note; a name that clang knows says the first alone; `_Clang' is the scope's own spelling
[[__clang__::optnon]] void c1(void);
[[__clang__::optnone]] void c2(void);
[[__gnu__::cold]] void c3(void);
[[__clang__::optnon, gnu::cold]] void c4(void);
[[_Clang::optnon]] void c5(void);
[[__clang__::__optnone__]] void c6(void);
[[clang::__optnon__]] void c7(void);
[[__clang__::zzzq]] int c8;
int main(void) { return 0; }
