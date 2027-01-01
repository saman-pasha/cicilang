extern "C" int printf(const char *, ...);
int main() { union V { int x; char c; int m() { return x; } } u = {65}; printf("%d %d\n", u.m(), (int)sizeof u); }
