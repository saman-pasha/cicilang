extern "C" int printf(const char *, ...);
int main() { struct point { int x; }; point point = { 3 }; printf("%d\n", point.x); }
