extern "C" int printf(const char *, ...);
int w = 2;
int main() { int & w = ::w; w = 8; printf("%d\n", w); }
