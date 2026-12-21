// a scope that is another predefined macro (1.6.169): its body stands there, clang's parse stops at it, and no word of the
// attribute is said -- `[[__GNUC__::cold]]' was `unknown attribute '__GNUC__::cold' ignored'; a body that is a number at file
// scope says clang's two errors of the parse, `expected ']'' and `expected identifier or '('' (1.6.191): four lines
[[__GNUC__::cold]] void c1(void);
[[__STDC__::x]] void c2(void);
int main(void) { return 0; }
