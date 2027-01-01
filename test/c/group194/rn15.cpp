extern "C" int printf(const char *, ...); namespace n { int v = 2; } int main() { int &&w = n::v; }
