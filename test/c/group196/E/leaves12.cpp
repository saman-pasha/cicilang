extern "C" int printf(const char *, ...);
int main() { int t = 9; enum class s { t = 5 }; int s = t; printf("%d %d\n", s, (int) s::t); }
