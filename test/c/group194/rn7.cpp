extern "C" int printf(const char *, ...); namespace n { int v = 2; const int c = 4; } int &g = n::v; const int &h = n::c; int main() { g = 8; printf("%d %d\n", n::v, h); }
