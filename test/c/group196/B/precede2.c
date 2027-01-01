#define NAME f
#define ATT __attribute__((weak))
int f(void) { return 1; }
int NAME(void) __attribute__((visibility("hidden")));
int g(void) { return 1; }
int g(void) __attribute__((visibility("hidden")));
int h(void) { return 1; }
#define DECL int h(void) __attribute__((visibility("hidden")))
DECL;
int main(void) { return 0; }
