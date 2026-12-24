#include <immintrin.h>
float g(unsigned short h) { return _cvtsh_ss(h); }
unsigned short h(float f) { return _cvtss_sh(f, _MM_FROUND_TO_NEAREST_INT); }
int main(void) { return !(g(0x3e00) == 1.5f && h(1.5f) == 0x3e00); }
