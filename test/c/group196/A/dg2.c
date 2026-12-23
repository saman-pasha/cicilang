#define QUIET_BEGIN _Pragma("clang diagnostic push") _Pragma("clang diagnostic ignored \"-Wconstant-conversion\"")
#define QUIET_END _Pragma("clang diagnostic pop")
QUIET_BEGIN
signed char a = 300;
QUIET_END
signed char b = 300;
int f(void) {
  QUIET_BEGIN signed char c = 300; QUIET_END
  signed char d = 300; return c + d; }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wreturn-type"
int g(void) { }
#pragma clang diagnostic pop
int h(void) { }
int main(void) { return 0; }
