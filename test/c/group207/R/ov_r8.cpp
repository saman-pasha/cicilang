extern "C" int printf(const char *, ...);
int f(...) { return 1; } template <class T> int f(T) { return 2; } int f(const char (&)[3]) { return 3; }
int h(...) { return 1; } template <class T, int N> int h(T (&)[N]) { return 3; } int h(bool) { return 5; }
int m(...) { return 1; } template <class T> int m(T &&) { return 3; } int m(const char *) { return 5; } int m(const wchar_t (&)[3]) { return 7; }
int main() { printf("%d %d %d %d %d\n", f("xy"), f("xyz"), h("xy"), m("xy"), m(L"xy")); }
