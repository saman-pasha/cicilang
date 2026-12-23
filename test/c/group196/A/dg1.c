signed char a0 = 300;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wconstant-conversion"
signed char a1 = 300;
#pragma clang diagnostic pop
signed char a2 = 300;
#pragma GCC diagnostic error "-Wconstant-conversion"
signed char a3 = 300;
#pragma GCC diagnostic warning "-Wconstant-conversion"
signed char a4 = 300;
#pragma GCC diagnostic ignored "-Weverything"
signed char a5 = 300;
#pragma GCC diagnostic fatal "-Wconstant-conversion"
int main(void) { return 0; }
signed char a6 = 300;
