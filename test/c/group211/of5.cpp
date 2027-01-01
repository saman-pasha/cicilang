extern "C" int printf(const char *, ...);
int a[1] = {4};
int main() { [[maybe_unused]] int a[1] = {40}; printf("%d %d\n", ::a[0], a[0]); }
