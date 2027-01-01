/* a deprecated function's call under a member, an index and a star (1.6.196) */
struct E { int a; int b[2]; };
struct E mk(void) __attribute__((deprecated));
int *pi(void) __attribute__((deprecated));
int main(void) { int k = mk().a; k += mk().b[1]; *pi() = 3; pi()[2] = 4; return k + *pi(); }
