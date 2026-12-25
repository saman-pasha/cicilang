typedef int I4 __attribute__((vector_size(16))); typedef float F4 __attribute__((vector_size(16))); typedef float E4 __attribute__((ext_vector_type(4))); typedef int EI __attribute__((ext_vector_type(4))); typedef float E2 __attribute__((ext_vector_type(2))); typedef int EI2 __attribute__((ext_vector_type(2)));
int f(EI k, double a, float b) { return (k ? a : b).x; }
