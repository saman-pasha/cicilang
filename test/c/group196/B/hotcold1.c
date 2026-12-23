int g(void) __attribute__((hot));
int f(void);
__attribute__((cold)) int f(void) { return 1; }
int g(void) __attribute__((cold));
int g(void) __attribute__((cold));
__attribute__((__hot__)) int f(void);
int g(void) { return 0; }
int main(void) { return 0; }
