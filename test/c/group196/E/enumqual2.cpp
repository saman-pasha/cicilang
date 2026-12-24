extern "C" int printf(const char *, ...);
int main() { enum class s { t = 5 }; { int s = 4; printf("%d %d\n", s, (int) s::t); struct s2 { static int g() { return (int) s::t; } }; printf("%d\n", s2::g()); } s x = s::t; printf("%d\n", (int) x); }
