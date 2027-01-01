typedef float V __attribute__((vector_size(16))); typedef int I __attribute__((vector_size(16)));
int main(void) { float f = 1.0f; int i = __builtin_bit_cast(int, f); V v = {1}; I k = __builtin_bit_cast(I, v); return i != 0x3f800000 || k[0] != i; }
