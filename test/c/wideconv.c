char g1 = __LONG_MAX__;
signed char g2 = 0x7fffffffffffffffL;
unsigned char g3 = -9223372036854775807L - 1;
short g4 = 1152921504606846976L;
int g5 = 0x123456789abcdefL;
unsigned short g6 = 0xffffffffffffffffUL;
int g7 = -__LONG_MAX__;
char g8 = 576460752303423488L;
int main(void) { char l = __LONG_MAX__; unsigned char u = 0x8000000000000001UL; return l + u + g1 + g2 + g3 + g4 + g5 + g6 + g7 + g8; }
