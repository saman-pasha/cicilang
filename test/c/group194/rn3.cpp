extern "C" int printf(const char *, ...); namespace n { int v = 2; } int main() { auto &w = n::v; w = 8; auto &&z = n::v; z++; const auto &q = n::v; printf("%d %d\n", n::v, q); }
