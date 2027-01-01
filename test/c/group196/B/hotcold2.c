__attribute__((hot, cold)) int f(void) { return 1; }
int g(void) __attribute__((hot));
int g(void) __attribute__((cold));
__attribute__((hot)) __attribute__((cold)) int h(void);
int main(void) { return f(); }
