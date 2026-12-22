extern "C" int printf(const char *, ...); namespace n { const int c = 3; } int &ret() { return n::c; } int main() { }
