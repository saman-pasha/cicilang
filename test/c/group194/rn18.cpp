extern "C" int printf(const char *, ...); namespace n { long l = 2; const int c = 3; } int &ret() { return n::l; } int main() { }
